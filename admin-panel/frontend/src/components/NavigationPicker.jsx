import { Home, Newspaper, Flag, Trophy, Users, Calendar } from 'lucide-react';

// All available deep link routes in the Flutter app
export const APP_ROUTES = [
  {
    route: '/home',
    label: 'Home',
    description: 'App home screen',
    icon: Home,
    color: 'text-f1-red',
    bg: 'bg-f1-red/10 border-f1-red/30',
    activeBg: 'bg-f1-red/20 border-f1-red',
  },
  {
    route: '/news',
    label: 'News',
    description: 'News feed screen',
    icon: Newspaper,
    color: 'text-blue-400',
    bg: 'bg-blue-500/10 border-blue-500/30',
    activeBg: 'bg-blue-500/20 border-blue-500',
  },
  {
    route: '/race',
    label: 'Race',
    description: 'Live race screen',
    icon: Flag,
    color: 'text-f1-gold',
    bg: 'bg-f1-gold/10 border-f1-gold/30',
    activeBg: 'bg-f1-gold/20 border-f1-gold',
  },
  {
    route: '/standings',
    label: 'Standings',
    description: 'Driver & constructor standings',
    icon: Trophy,
    color: 'text-f1-teal',
    bg: 'bg-f1-teal/10 border-f1-teal/30',
    activeBg: 'bg-f1-teal/20 border-f1-teal',
  },
  {
    route: '/drivers',
    label: 'Drivers',
    description: 'Drivers list screen',
    icon: Users,
    color: 'text-purple-400',
    bg: 'bg-purple-500/10 border-purple-500/30',
    activeBg: 'bg-purple-500/20 border-purple-500',
  },
  {
    route: '/schedule',
    label: 'Schedule',
    description: 'Race schedule screen',
    icon: Calendar,
    color: 'text-orange-400',
    bg: 'bg-orange-500/10 border-orange-500/30',
    activeBg: 'bg-orange-500/20 border-orange-500',
  },
];

/**
 * NavigationPicker component
 * Visual grid selector for choosing a notification deep link route
 */
const NavigationPicker = ({ value, onChange, label = 'Notification Navigates To' }) => {
  return (
    <div>
      <label className="f1-label">{label}</label>
      <p className="text-text-tertiary text-xs mb-3">
        When user taps the notification, this screen will open
      </p>
      <div className="grid grid-cols-2 sm:grid-cols-3 gap-2">
        {APP_ROUTES.map(({ route, label: routeLabel, description, icon: Icon, color, bg, activeBg }) => {
          const isSelected = value === route;
          return (
            <button
              key={route}
              type="button"
              onClick={() => onChange(route)}
              className={`flex items-center gap-3 p-3 rounded-xl border text-left transition-all duration-200
                ${isSelected ? activeBg : `${bg} hover:opacity-90`}`}
            >
              <div className={`w-8 h-8 rounded-lg flex items-center justify-center flex-shrink-0
                ${isSelected ? 'bg-white/10' : 'bg-bg-primary/50'}`}
              >
                <Icon size={16} className={color} />
              </div>
              <div className="min-w-0">
                <p className={`font-bold text-sm ${isSelected ? 'text-white' : 'text-text-secondary'}`}>
                  {routeLabel}
                </p>
                <p className="text-text-tertiary text-xs truncate">{description}</p>
              </div>
              {isSelected && (
                <div className="ml-auto w-2 h-2 rounded-full bg-f1-red flex-shrink-0" />
              )}
            </button>
          );
        })}
      </div>
      {value && (
        <div className="mt-2 flex items-center gap-2">
          <span className="text-text-tertiary text-xs">Selected route:</span>
          <code className="text-f1-red text-xs font-mono bg-f1-red/10 px-2 py-0.5 rounded">{value}</code>
        </div>
      )}
    </div>
  );
};

export default NavigationPicker;
