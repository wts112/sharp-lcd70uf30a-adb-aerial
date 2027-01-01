package app.orchard.tv.box;

import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.widget.Toast;

public class MainActivity extends Activity {
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        Intent i = new Intent();
        i.setClassName("com.android.FactoryAdjust", "com.android.FactoryAdjust.FactoryActivity");
        i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        try {
            startActivity(i);
        } catch (Exception e) {
            Toast.makeText(this, "打不开工程菜单: " + e.getMessage(), Toast.LENGTH_LONG).show();
        }
        finish();
    }
}
