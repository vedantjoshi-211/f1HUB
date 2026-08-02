import { APP_ROUTES } from '../components/NavigationPicker';
import { Smartphone, ArrowRight, Info } from 'lucide-react';

const NavigationConfig = () => {
  return (
    <div className="space-y-6">
      <div className="page-header">
        <div>
          <h1 className="page-title">Navigation Config</h1>
          <p className="page-subtitle">Deep link routes available for notification navigation</p>
        </div>
      </div>

      {/* Explainer */}
      <div className="f1-card border border-f1-gold/20 bg-f1-gold/5">
        <div className="flex gap-3">
          <Info size={18} className="text-f1-gold flex-shrink-0 mt-0.5" />
          <div>
            <p className="text-white font-semibold text-sm">How Navigation Works</p>
            <p className="text-text-secondary text-sm mt-1">
              When a user taps a push notification, the Flutter app reads the <code className="text-f1-red bg-f1-red/10 px-1 rounded text-xs">route</code> field
              from the notification data payload and navigates to the corresponding screen.
              You can select the destination when composing any notification.
            </p>
          </div>
        </div>
      </div>

      {/* Route map */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        {APP_ROUTES.map(({ route, label, description, icon: Icon, color, activeBg }) => (
          <div key={route} className="f1-card border border-border-highlight hover:border-border
                                     transition-all duration-200 group">
            <div className="flex items-center gap-4">
              {/* Phone mockup icon */}
              <div className="w-12 h-12 rounded-xl bg-bg-elevated flex items-center justify-center flex-shrink-0
                              group-hover:bg-bg-card transition-colors">
                <Icon size={20} className={color} />
              </div>

              {/* Info */}
              <div className="flex-1">
                <div className="flex items-center gap-2 mb-0.5">
                  <p className="text-white font-bold">{label} Screen</p>
                </div>
                <p className="text-text-tertiary text-xs">{description}</p>
              </div>

              {/* Arrow */}
              <ArrowRight size={16} className="text-text-tertiary group-hover:text-white transition-colors" />
            </div>

            {/* Route code */}
            <div className="mt-4 flex items-center justify-between p-3 rounded-lg bg-bg-elevated">
              <div>
                <p className="text-text-tertiary text-xs uppercase tracking-widest mb-1 font-semibold">Route</p>
                <code className="text-f1-red font-mono text-sm">{route}</code>
              </div>
              <div className="text-right">
                <p className="text-text-tertiary text-xs uppercase tracking-widest mb-1 font-semibold">Flutter Handler</p>
                <code className="text-text-secondary font-mono text-xs">onMessageOpenedApp</code>
              </div>
            </div>
          </div>
        ))}
      </div>

      {/* Flutter integration guide */}
      <div className="f1-card border border-border-highlight">
        <h3 className="text-white font-black mb-4 flex items-center gap-2">
          <Smartphone size={18} className="text-f1-teal" />
          Flutter Integration (auto-handled by app)
        </h3>
        <div className="space-y-3">
          <p className="text-text-secondary text-sm">
            The Flutter app handles deep linking via the FCM <code className="text-f1-red bg-f1-red/10 px-1 rounded text-xs">data</code> payload:
          </p>
          <div className="bg-bg-primary rounded-lg p-4 overflow-x-auto">
            <pre className="text-sm font-mono">
              <span className="text-text-tertiary">// FCM data payload (sent automatically)</span>{'\n'}
              <span className="text-f1-gold">{'{'}</span>{'\n'}
              {'  '}<span className="text-f1-teal">"route"</span>: <span className="text-green-400">"/news"</span>,{'\n'}
              {'  '}<span className="text-f1-teal">"click_action"</span>: <span className="text-green-400">"FLUTTER_NOTIFICATION_CLICK"</span>,{'\n'}
              {'  '}<span className="text-f1-teal">"newsId"</span>: <span className="text-green-400">"&lt;article_id&gt;"</span>,{'\n'}
              {'  '}<span className="text-f1-teal">"timestamp"</span>: <span className="text-green-400">"&lt;unix_ms&gt;"</span>{'\n'}
              <span className="text-f1-gold">{'}'}</span>
            </pre>
          </div>
          <p className="text-text-tertiary text-xs">
            The Flutter app's notification handler reads <code className="text-f1-red bg-f1-red/10 px-1 rounded text-xs">message.data['route']</code> and
            uses <code className="text-f1-teal bg-f1-teal/10 px-1 rounded text-xs">Navigator.pushNamed()</code> to navigate to the correct screen.
          </p>
        </div>
      </div>
    </div>
  );
};

export default NavigationConfig;
