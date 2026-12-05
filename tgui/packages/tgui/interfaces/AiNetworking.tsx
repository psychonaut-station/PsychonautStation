import { Fragment } from 'react';
import {
  Box,
  Button,
  LabeledList,
  NoticeBox,
  Section,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Data = {
  locked: BooleanLike;
  label: string;
  is_connected: string | null;
  possible_targets: string[];
};

export const AiNetworking = () => {
  const { act, data } = useBackend<Data>();
  const possibleTargets = data.possible_targets || [];

  if (data.locked) {
    return (
      <Window width={500} height={450}>
        <Window.Content scrollable>
          <Section title="Lockscreen">
            <NoticeBox textAlign="center" danger>
              Machine locked
            </NoticeBox>
            <Box textAlign="center">
              <Button
                icon="lock-open"
                color="good"
                onClick={() => act('toggle_lock')}
              >
                Unlock
              </Button>
            </Box>
          </Section>
        </Window.Content>
      </Window>
    );
  }

  return (
    <Window width={500} height={450}>
      <Window.Content scrollable>
        <Section
          title={`Networking | ${data.label}`}
          buttons={
            <>
              <Button
                icon="lock"
                color="bad"
                onClick={() => act('toggle_lock')}
              >
                Lock
              </Button>
              <Button icon="pen" onClick={() => act('switch_label')}>
                Set Label
              </Button>
            </>
          }
        >
          <LabeledList>
            {possibleTargets.map((target) => (
              <Fragment key={target}>
                <LabeledList.Item
                  label={target}
                  buttons={
                    data.is_connected === target ? (
                      <Button
                        icon="eject"
                        color="bad"
                        disabled={!data.is_connected}
                        onClick={() => act('disconnect')}
                      >
                        Disconnect
                      </Button>
                    ) : (
                      <Button
                        icon="wifi"
                        disabled={!!data.is_connected}
                        onClick={() =>
                          act('connect', { target_label: target })
                        }
                      >
                        Connect
                      </Button>
                    )
                  }
                />
                <LabeledList.Divider />
              </Fragment>
            ))}
          </LabeledList>
        </Section>
      </Window.Content>
    </Window>
  );
};
