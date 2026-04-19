import {
  View, Text, StyleSheet, ScrollView, TouchableOpacity, Alert, Image,
} from 'react-native';
import { useRouter } from 'expo-router';
import { Ionicons } from '@expo/vector-icons';
import { LinearGradient } from 'expo-linear-gradient';
import { SafeAreaView } from 'react-native-safe-area-context';
import { useAuth } from '../../src/context/AuthContext';
import { theme } from '../../src/constants/theme';

export default function Profile() {
  const router = useRouter();
  const { user, logout } = useAuth();

  const doLogout = () => {
    Alert.alert('Sign Out', 'Are you sure?', [
      { text: 'Cancel', style: 'cancel' },
      {
        text: 'Sign Out', style: 'destructive',
        onPress: async () => {
          await logout();
          router.replace('/(auth)/login');
        },
      },
    ]);
  };

  const isAdmin = user?.role === 'super_admin' || user?.role === 'admin';

  return (
    <SafeAreaView style={styles.container} edges={['top']}>
      <ScrollView contentContainerStyle={{ paddingBottom: 40 }}>
        <LinearGradient colors={['#8B1515', '#630B0B']} style={styles.header}>
          <View style={styles.avatar}>
            <Text style={styles.avatarText}>{(user?.full_name || 'D').charAt(0).toUpperCase()}</Text>
          </View>
          <Text style={styles.name}>{user?.full_name}</Text>
          <Text style={styles.mobile}>+91 {user?.mobile}</Text>
          <View style={styles.roleBadge}>
            <Ionicons name="shield-checkmark" size={12} color={theme.colors.secondary} />
            <Text style={styles.roleText}>{user?.role?.replace('_', ' ').toUpperCase()}</Text>
          </View>
        </LinearGradient>

        {isAdmin && (
          <TouchableOpacity
            testID="profile-admin-btn"
            activeOpacity={0.9}
            onPress={() => router.push('/admin')}
            style={styles.adminCard}
          >
            <LinearGradient colors={['#D4AF37', '#AA8721']} style={styles.adminGrad}>
              <Ionicons name="shield-checkmark" size={32} color="#fff" />
              <View style={{ flex: 1, marginLeft: 14 }}>
                <Text style={styles.adminTitle}>Admin Panel</Text>
                <Text style={styles.adminSub}>Manage temples, poojas, users & more</Text>
              </View>
              <Ionicons name="arrow-forward" size={22} color="#fff" />
            </LinearGradient>
          </TouchableOpacity>
        )}

        <View style={styles.section}>
          <Text style={styles.sectionTitle}>Account Details</Text>
          <InfoRow icon="mail-outline" label="Email" value={user?.email} />
          <InfoRow icon="home-outline" label="Address" value={user?.address} />
          <InfoRow icon="location-outline" label="City" value={`${user?.city}, ${user?.pincode}`} />
        </View>

        <View style={styles.section}>
          <Text style={styles.sectionTitle}>Quick Links</Text>
          <MenuItem icon="receipt-outline" label="My Bookings" onPress={() => router.push('/(tabs)/bookings')} testID="profile-bookings-btn" />
          <MenuItem icon="business-outline" label="Browse Temples" onPress={() => router.push('/(tabs)/temples')} testID="profile-temples-btn" />
          <MenuItem icon="radio-outline" label="Live Streams" onPress={() => router.push('/(tabs)/live')} testID="profile-live-btn" />
          <MenuItem icon="help-circle-outline" label="Help & Support" onPress={() => Alert.alert('Support', 'Coming soon')} testID="profile-help-btn" />
        </View>

        <TouchableOpacity testID="profile-logout-btn" style={styles.logoutBtn} onPress={doLogout}>
          <Ionicons name="log-out-outline" size={20} color={theme.colors.danger} />
          <Text style={styles.logoutText}>Sign Out</Text>
        </TouchableOpacity>

        <Text style={styles.footer}>🙏 Sri Pooja Homam v1.0</Text>
      </ScrollView>
    </SafeAreaView>
  );
}

function InfoRow({ icon, label, value }: any) {
  return (
    <View style={styles.infoRow}>
      <Ionicons name={icon} size={18} color={theme.colors.primary} />
      <View style={{ flex: 1, marginLeft: 12 }}>
        <Text style={styles.infoLabel}>{label}</Text>
        <Text style={styles.infoVal}>{value || '—'}</Text>
      </View>
    </View>
  );
}

function MenuItem({ icon, label, onPress, testID }: any) {
  return (
    <TouchableOpacity testID={testID} activeOpacity={0.7} onPress={onPress} style={styles.menuItem}>
      <Ionicons name={icon} size={20} color={theme.colors.primary} />
      <Text style={styles.menuLabel}>{label}</Text>
      <Ionicons name="chevron-forward" size={18} color={theme.colors.textMuted} />
    </TouchableOpacity>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, backgroundColor: theme.colors.bg },
  header: {
    alignItems: 'center', paddingTop: 20, paddingBottom: 30,
    borderBottomLeftRadius: 30, borderBottomRightRadius: 30,
  },
  avatar: {
    width: 84, height: 84, borderRadius: 42,
    backgroundColor: theme.colors.secondary,
    alignItems: 'center', justifyContent: 'center',
    borderWidth: 3, borderColor: '#fff',
  },
  avatarText: { color: theme.colors.primary, fontSize: 36, fontWeight: '800' },
  name: { color: '#fff', fontSize: 22, fontWeight: '700', marginTop: 12 },
  mobile: { color: 'rgba(255,255,255,0.75)', fontSize: 13, marginTop: 2 },
  roleBadge: {
    flexDirection: 'row', alignItems: 'center', gap: 4, marginTop: 10,
    backgroundColor: 'rgba(212,175,55,0.2)', borderWidth: 1, borderColor: theme.colors.secondary,
    paddingHorizontal: 12, paddingVertical: 4, borderRadius: 999,
  },
  roleText: { color: theme.colors.secondary, fontSize: 11, fontWeight: '800', letterSpacing: 1 },

  adminCard: { marginHorizontal: 20, marginTop: 18, borderRadius: 20, overflow: 'hidden' },
  adminGrad: { flexDirection: 'row', alignItems: 'center', padding: 18 },
  adminTitle: { color: '#fff', fontSize: 18, fontWeight: '800' },
  adminSub: { color: 'rgba(255,255,255,0.9)', fontSize: 12, marginTop: 2 },

  section: { marginTop: 22, paddingHorizontal: 20 },
  sectionTitle: { fontSize: 13, fontWeight: '800', color: theme.colors.textMuted, letterSpacing: 1.5, marginBottom: 10 },

  infoRow: {
    flexDirection: 'row', alignItems: 'center',
    backgroundColor: '#fff', padding: 14, borderRadius: 14,
    borderWidth: 1, borderColor: theme.colors.border, marginBottom: 8,
  },
  infoLabel: { fontSize: 11, color: theme.colors.textMuted, textTransform: 'uppercase', letterSpacing: 1 },
  infoVal: { fontSize: 14, color: theme.colors.text, marginTop: 2, fontWeight: '600' },

  menuItem: {
    flexDirection: 'row', alignItems: 'center', gap: 12,
    backgroundColor: '#fff', padding: 16, borderRadius: 14,
    borderWidth: 1, borderColor: theme.colors.border, marginBottom: 8,
  },
  menuLabel: { flex: 1, fontSize: 14, fontWeight: '600', color: theme.colors.text },

  logoutBtn: {
    marginTop: 24, marginHorizontal: 20,
    flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: 8,
    padding: 14, borderRadius: 14,
    backgroundColor: '#FFEBEE', borderWidth: 1, borderColor: '#FFCDD2',
  },
  logoutText: { color: theme.colors.danger, fontWeight: '700', fontSize: 14 },

  footer: { textAlign: 'center', marginTop: 30, color: theme.colors.textMuted, fontSize: 12 },
});
