import { NoticeBox, Section, Stack } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import {
  AtmosHandbookContent,
  atmosHandbookHooks,
} from './common/AtmosHandbook';
import type { Gasmix } from './common/GasmixParser';
import { GasmixParser } from './common/GasmixParser';

export type GasAnalyzerData = {
  gasmixes: Gasmix[] | null;
  roughReadings?: BooleanLike;
};

export const GasAnalyzerContent = () => {
  const { data } = useBackend<GasAnalyzerData>();
  const { gasmixes, roughReadings } = data;
  const [setActiveGasId, setActiveReactionId] = atmosHandbookHooks();
  return (
    <Stack vertical fill>
      {!!roughReadings && (
        <Stack.Item>
          <NoticeBox>
            You can only make rough sense of these readings.
          </NoticeBox>
        </Stack.Item>
      )}
      <Stack.Item>
        {gasmixes?.map((gasmix) => (
          <Section title={gasmix.name} key={gasmix.reference}>
            <GasmixParser
              gasmix={gasmix}
              gasesOnClick={roughReadings ? undefined : setActiveGasId}
              reactionOnClick={roughReadings ? undefined : setActiveReactionId}
            />
          </Section>
        ))}
      </Stack.Item>
      {!roughReadings && (
        <Stack.Item grow>
          <AtmosHandbookContent />
        </Stack.Item>
      )}
    </Stack>
  );
};

export const GasAnalyzer = () => {
  return (
    <Window width={500} height={500}>
      <Window.Content>
        <GasAnalyzerContent />
      </Window.Content>
    </Window>
  );
};
