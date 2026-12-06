import {
  Box,
  Button,
  LabeledList,
  NoticeBox,
  ProgressBar,
  Section,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type RevivalJob = {
  name: string;
  area: string;
  coords: string;
  progress: number;
  required: number;
  integrity: number;
};

type ServerInfo = {
  area: string;
  working: BooleanLike;
  temp: number;
  ambient_temp: number;
  card_capacity: number;
  total_cpu: number;
  ram: number;
};

type Data = {
  has_ai_net: BooleanLike;
  network_name?: string;
  network_assigned_cpu?: number;
  total_cpu?: number;
  revival_cpu?: number;
  revival_jobs?: RevivalJob[];
  servers?: ServerInfo[];
};

export const AiServerConsole = () => {
  const { act, data } = useBackend<Data>();
  const servers = data.servers || [];
  const revivalJobs = data.revival_jobs || [];

  return (
    <Window width={560} height={560}>
      <Window.Content scrollable>
        <Section
          title="AI Network Control"
          buttons={
            <>
              <Button
                icon="heart-pulse"
                color="good"
                disabled={!data.has_ai_net || !revivalJobs.length}
                onClick={() => act('enable_revival')}
              >
                Prioritize Revival
              </Button>
              <Button
                icon="ban"
                disabled={!data.has_ai_net || !data.revival_cpu}
                onClick={() => act('disable_revival')}
              >
                Stop Revival
              </Button>
            </>
          }
        >
          {!data.has_ai_net && (
            <NoticeBox>
              No AI network connection. Use a multitool to link this console
              wirelessly to an AI Data Core or Server Cabinet, or place it in an
              area with AI hardware.
            </NoticeBox>
          )}
          {!!data.has_ai_net && (
            <LabeledList>
              <LabeledList.Item label="Network">
                {data.network_name}
              </LabeledList.Item>
              <LabeledList.Item label="Network CPU">
                {((data.network_assigned_cpu || 0) * 100).toFixed(1)}% (
                {(
                  (data.total_cpu || 0) * (data.network_assigned_cpu || 0)
                ).toFixed(1)}{' '}
                THz)
              </LabeledList.Item>
              <LabeledList.Item label="Revival CPU">
                {((data.revival_cpu || 0) * 100).toFixed(1)}%
              </LabeledList.Item>
            </LabeledList>
          )}
        </Section>
        <Section title="Positronic Brain AI Recovery">
          {!revivalJobs.length && (
            <NoticeBox>
              No AI backup positronic brains are inserted into connected AI data
              cores.
            </NoticeBox>
          )}
          {revivalJobs.map((job, index) => (
            <Section key={`${job.name}-${index}`} title={job.name}>
              <Box>
                Location:{' '}
                <Box inline bold>
                  {job.area}
                </Box>{' '}
                ({job.coords})
              </Box>
              <ProgressBar
                value={job.progress}
                maxValue={job.required || 1}
                ranges={{
                  good: [(job.required || 1) * 0.75, Infinity],
                  average: [
                    (job.required || 1) * 0.35,
                    (job.required || 1) * 0.75,
                  ],
                  bad: [-Infinity, (job.required || 1) * 0.35],
                }}
              >
                {job.progress.toFixed(1)} / {job.required} reconstruction
              </ProgressBar>
              <ProgressBar
                value={job.integrity}
                maxValue={100}
                ranges={{
                  good: [50, Infinity],
                  average: [20, 50],
                  bad: [-Infinity, 20],
                }}
              >
                {job.integrity}% neural integrity
              </ProgressBar>
            </Section>
          ))}
        </Section>
        <Section title="Server Overview">
          {!servers.length && (
            <NoticeBox>No server cabinets detected on the AI network.</NoticeBox>
          )}
          {servers.map((server, index) => (
            <Section key={`${server.area}-${index}`}>
              <Box textAlign="center">
                Location:{' '}
                <Box inline bold>
                  {server.area}
                </Box>
              </Box>
              <Box textAlign="center">
                Status:{' '}
                <Box inline bold color={server.working ? 'good' : 'bad'}>
                  {server.working ? 'ONLINE' : 'OFFLINE'}
                </Box>
              </Box>
              <ProgressBar
                ranges={{
                  good: [-Infinity, 305],
                  average: [305, 333],
                  bad: [333, Infinity],
                }}
                value={server.temp}
                maxValue={360}
              >
                Core: {server.temp} K / Room: {server.ambient_temp} K
              </ProgressBar>
              <Box textAlign="center">
                Capacity:{' '}
                <Box inline bold>
                  {server.card_capacity} racks
                </Box>
              </Box>
              <Box textAlign="center">
                CPU Power:{' '}
                <Box inline bold>
                  {server.total_cpu} THz
                </Box>
              </Box>
              <Box textAlign="center">
                RAM Capacity:{' '}
                <Box inline bold>
                  {server.ram} TB
                </Box>
              </Box>
            </Section>
          ))}
        </Section>
      </Window.Content>
    </Window>
  );
};
