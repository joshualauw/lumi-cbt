import { render, screen } from '@testing-library/react-native';
import { Text } from 'react-native';

describe('test setup', () => {
  it('renders a React Native component', async () => {
    await render(<Text>Lumi</Text>);

    expect(screen.getByText('Lumi')).toBeTruthy();
  });
});
