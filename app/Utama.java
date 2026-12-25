package id.karaoke.panggung;

import android.app.Activity;
import android.content.Context;
import android.content.SharedPreferences;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.view.MotionEvent;
import android.os.Bundle;
import android.view.View;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.TextView;
import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.io.OutputStream;

public class Utama extends Activity {
  static final String K = "/data/adb/karaoke";
  static final String STATUS = "if pidof mixer >/dev/null; then echo 'MIXER JALAN'; else echo 'MIXER MATI'; fi; tail -n 6 " + K + "/log.txt 2>/dev/null";
  Fader musik, mik;
  Process shell;
  TextView status;
  Button mulai, stop, cek;
  SharedPreferences simpan;

  public void onCreate(Bundle b) {
    super.onCreate(b);
    simpan = getSharedPreferences("volume", MODE_PRIVATE);
    LinearLayout l = new LinearLayout(this);
    l.setOrientation(LinearLayout.VERTICAL);
    l.setPadding(48, 48, 48, 48);
    LinearLayout baris = new LinearLayout(this);
    musik = new Fader(this, "MUSIK", simpan.getInt("musik", 60));
    mik = new Fader(this, "MIK", simpan.getInt("mik", 100));
    baris.addView(musik, new LinearLayout.LayoutParams(0, -1, 1));
    baris.addView(mik, new LinearLayout.LayoutParams(0, -1, 1));
    l.addView(baris, new LinearLayout.LayoutParams(-1, 0, 1));
    mulai = tombol(l, "MULAI");
    stop = tombol(l, "STOP");
    cek = tombol(l, "CEK STATUS");
    status = new TextView(this);
    status.setTextSize(16);
    l.addView(status);
    setContentView(l);

    mulai.setOnClickListener(new View.OnClickListener() {
      public void onClick(View v) {
        kirim();
        int m = musik.nilai, n = mik.nilai;
        jalankan("nohup sh " + K + "/jalan.sh " + m + " " + n + " > " + K + "/log.txt 2>&1 & sleep 18; " + STATUS);
      }
    });
    stop.setOnClickListener(new View.OnClickListener() {
      public void onClick(View v) { jalankan("sh " + K + "/stop.sh"); }
    });
    cek.setOnClickListener(new View.OnClickListener() {
      public void onClick(View v) { jalankan(STATUS); }
    });
    jalankan(STATUS);
  }

  void kirim() {
    simpan.edit().putInt("musik", musik.nilai).putInt("mik", mik.nilai).apply();
    String c = "echo " + musik.nilai + " " + mik.nilai + " > " + K + "/vol.txt\n";
    try {
      if (shell == null) shell = new ProcessBuilder("su").start();
      OutputStream o = shell.getOutputStream();
      o.write(c.getBytes());
      o.flush();
    } catch (Exception e) {
      shell = null;
      status.setText("Gagal mengatur volume: " + e.getMessage());
    }
  }

  class Fader extends View {
    final String judul;
    int nilai;
    final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);

    Fader(Context c, String judul, int awal) {
      super(c);
      this.judul = judul;
      nilai = awal;
    }

    protected void onDraw(Canvas g) {
      float w = getWidth(), h = getHeight();
      float x = w / 2, atas = 90, bawah = h - 110;
      float y = bawah - (bawah - atas) * nilai / 200f;
      p.setTextAlign(Paint.Align.CENTER);
      p.setTextSize(42);
      p.setColor(0xff888888);
      g.drawText(judul, x, 45, p);
      g.drawText(nilai + "%", x, h - 20, p);
      g.drawRect(x - 8, atas, x + 8, bawah, p);
      p.setColor(0xff00a884);
      g.drawRect(x - 8, y, x + 8, bawah, p);
      g.drawRect(x - 80, y - 32, x + 80, y + 32, p);
      p.setColor(0xffffffff);
      g.drawRect(x - 70, y - 4, x + 70, y + 4, p);
    }

    public boolean onTouchEvent(MotionEvent e) {
      float atas = 90, bawah = getHeight() - 110;
      int baru = Math.round((bawah - e.getY()) * 200 / (bawah - atas));
      baru = Math.max(0, Math.min(200, baru));
      if (baru != nilai) {
        nilai = baru;
        invalidate();
        kirim();
      }
      return true;
    }
  }

  Button tombol(LinearLayout l, String judul) {
    Button b = new Button(this);
    b.setText(judul);
    l.addView(b);
    return b;
  }

  void aktif(boolean ya) {
    mulai.setEnabled(ya);
    stop.setEnabled(ya);
    cek.setEnabled(ya);
  }

  void jalankan(final String perintah) {
    aktif(false);
    status.setText("Tunggu...");
    new Thread(new Runnable() {
      public void run() {
        final StringBuilder hasil = new StringBuilder();
        try {
          Process p = new ProcessBuilder("su", "-c", perintah).redirectErrorStream(true).start();
          BufferedReader r = new BufferedReader(new InputStreamReader(p.getInputStream()));
          String baris;
          while ((baris = r.readLine()) != null) hasil.append(baris).append('\n');
          p.waitFor();
        } catch (Exception e) {
          hasil.append("Gagal: ").append(e.getMessage());
        }
        runOnUiThread(new Runnable() {
          public void run() {
            status.setText(hasil.toString());
            aktif(true);
          }
        });
      }
    }).start();
  }
}
