import { useState } from 'react';
import {
  Box,
  Button,
  Divider,
  Input,
  LabeledControls,
  LabeledList,
  NumberInput,
  ProgressBar,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type AvailableProject = {
  name: string;
  category: string;
  available: BooleanLike;
  assigned_cpu?: number;
  research_cost?: number;
  research_progress?: number;
  ram_required?: number;
  research_requirements?: string;
  description?: string;
};

type CompletedProject = {
  name: string;
  category: string;
  can_be_run: BooleanLike;
  running: BooleanLike;
  ram_required?: number;
  description?: string;
};

type ChargeableAbility = {
  name: string;
  project_name: string;
  uses: number;
  max_uses: number;
  assigned_cpu?: number;
  progress?: number;
  cost?: number;
};

type Data = {
  integrity?: number;
  location_name?: string;
  location_coords?: string;
  temperature?: number;
  current_cpu?: number;
  max_cpu?: number;
  used_cpu?: number;
  current_ram?: number;
  max_ram?: number;
  used_ram?: number;
  human_only?: BooleanLike;
  categories?: string[];
  available_projects?: AvailableProject[];
  completed_projects?: CompletedProject[];
  chargeable_abilities?: ChargeableAbility[];
  project_type_count?: number;
  loaded_project_count?: number;
};

const percentInputProps = {
  animated: true,
  tickWhileDragging: true,
  step: 1,
  stepPixelSize: 2,
};

export const AiDashboard = () => {
  const { data } = useBackend<Data>();
  const [tab, setTab] = useState(1);
  const amountOfCpu = (data.current_cpu || 0) * (data.max_cpu || 0);

  return (
    <Window width={800} height={600} title="Dashboard">
      <Window.Content scrollable>
        <Section title="Status">
          <LabeledControls>
            <LabeledControls.Item label="System Integrity">
              <ProgressBar
                ranges={{
                  good: [50, 100],
                  average: [25, 50],
                  bad: [0, 25],
                }}
                value={((data.integrity || 0) + 100) * 0.5}
                maxValue={100}
              >
                {(((data.integrity || 0) + 100) * 0.5).toFixed(1)}%
              </ProgressBar>
            </LabeledControls.Item>
            <LabeledControls.Item label="Current Uplink Location">
              <Box bold color="average">
                {data.location_name || 'Unknown'}
                <Box>({data.location_coords || 'N/A'})</Box>
              </Box>
            </LabeledControls.Item>
            <LabeledControls.Item label="Uplink Temperature">
              <ProgressBar
                ranges={{
                  good: [-Infinity, 333],
                  average: [333, 373],
                  bad: [373, Infinity],
                }}
                value={data.temperature || 0}
                maxValue={400}
              >
                {(data.temperature || 0).toFixed(1)}K
              </ProgressBar>
            </LabeledControls.Item>
          </LabeledControls>
          <Divider />
          <LabeledControls>
            <LabeledControls.Item label="Utilized CPU Power">
              <ProgressBar
                ranges={{
                  good: [(data.used_cpu || 0) * 0.7, Infinity],
                  average: [
                    (data.used_cpu || 0) * 0.3,
                    (data.used_cpu || 0) * 0.7,
                  ],
                  bad: [0, (data.used_cpu || 0) * 0.3],
                }}
                value={(data.used_cpu || 0) * amountOfCpu}
                maxValue={Math.max(amountOfCpu, 1)}
              >
                {((data.used_cpu || 0) * 100).toFixed(1)}% (
                {((data.used_cpu || 0) * amountOfCpu).toFixed(1)}/
                {amountOfCpu.toFixed(1)} THz)
              </ProgressBar>
            </LabeledControls.Item>
            <LabeledControls.Item label="">
              <Box minHeight="1.65em" />
            </LabeledControls.Item>
            <LabeledControls.Item label="Utilized RAM Capacity">
              <ProgressBar
                ranges={{
                  good: [(data.current_ram || 0) * 0.7, Infinity],
                  average: [
                    (data.current_ram || 0) * 0.3,
                    (data.current_ram || 0) * 0.7,
                  ],
                  bad: [0, (data.current_ram || 0) * 0.3],
                }}
                value={data.used_ram || 0}
                maxValue={Math.max(data.current_ram || 0, 1)}
              >
                {data.used_ram || 0} / {data.current_ram || 0} TB
              </ProgressBar>
            </LabeledControls.Item>
          </LabeledControls>
        </Section>
        <Divider />
        <Tabs>
          <Tabs.Tab selected={tab === 1} onClick={() => setTab(1)}>
            Available Projects
          </Tabs.Tab>
          <Tabs.Tab selected={tab === 2} onClick={() => setTab(2)}>
            Completed Projects
          </Tabs.Tab>
          <Tabs.Tab selected={tab === 3} onClick={() => setTab(3)}>
            Ability Charging
          </Tabs.Tab>
          <Tabs.Tab selected={tab === 4} onClick={() => setTab(4)}>
            Cloud Resources
          </Tabs.Tab>
        </Tabs>
        {tab === 1 && <AvailableProjects />}
        {tab === 2 && <CompletedProjects />}
        {tab === 3 && <AbilityCharging />}
        {tab === 4 && <NetworkingResources />}
      </Window.Content>
    </Window>
  );
};

const AvailableProjects = () => {
  const { act, data } = useBackend<Data>();
  const [search, setSearch] = useState('');
  const fallbackCategories = Array.from(
    new Set(
      (data.available_projects || [])
        .map((project) => project.category)
        .filter(Boolean),
    ),
  );
  const categories = data.categories?.length
    ? data.categories
    : fallbackCategories;
  const defaultCategory = fallbackCategories[0] || categories?.[0];
  const [selectedCategory, setCategory] = useState<string | undefined>(
    defaultCategory,
  );
  const activeCategory =
    selectedCategory && (categories || []).includes(selectedCategory)
      ? selectedCategory
      : defaultCategory;
  const hasActiveCategoryProjects = !!(data.available_projects || []).some(
    (project) => project.category === activeCategory,
  );
  const remainingCpu = Math.max(0, (1 - (data.used_cpu || 0)) * 100);
  const filteredProjects = (data.available_projects || []).filter((project) => {
    if (search) {
      const searchableString = String(project.name).toLowerCase();
      return searchableString.includes(search.toLowerCase());
    }
    if (!activeCategory || !hasActiveCategoryProjects) {
      return true;
    }
    return project.category === activeCategory;
  });

  return (
    <Section
      title="Available Projects"
      buttons={
        <Input
          value={search}
          placeholder="Search.."
          onChange={(value) => setSearch(typeof value === 'string' ? value : '')}
        />
      }
    >
      <Tabs>
        {(categories || []).map((category) => (
          <Tabs.Tab
            key={category}
            selected={!search && activeCategory === category}
            onClick={() => setCategory(category)}
          >
            {category}
          </Tabs.Tab>
        ))}
      </Tabs>
      {!filteredProjects.length && (
        <Box color="average" bold>
          No upgrades found for the current filter.
        </Box>
      )}
      {!filteredProjects.length &&
        (data.project_type_count || 0) > 0 &&
        (data.loaded_project_count || 0) === 0 && (
          <Box color="bad" bold>
            Upgrade registry failed to load project definitions.
          </Box>
        )}
      {filteredProjects.map((project) => (
        <Section
          key={project.name}
          title={
            <Box inline color={project.available ? 'lightgreen' : 'bad'}>
              {project.name} | {project.available ? 'Available' : 'Unavailable'}
            </Box>
          }
          buttons={
            <>
              <Box inline bold>
                Assigned CPU:&nbsp;
              </Box>
              <NumberInput
                {...percentInputProps}
                unit="%"
                value={(project.assigned_cpu || 0) * 100}
                minValue={0}
                maxValue={remainingCpu + (project.assigned_cpu || 0) * 100}
                onChange={(value) =>
                  act('allocate_cpu', {
                    project_name: project.name,
                    amount: Math.round((value / 100) * 100) / 100,
                  })
                }
              />
              <Button
                icon="arrow-up"
                disabled={(data.used_cpu || 0) === 1}
                onClick={() =>
                  act('max_cpu', {
                    project_name: project.name,
                  })
                }
              >
                Max
              </Button>
            </>
          }
        >
          <Box inline bold>
            Research Cost:&nbsp;
          </Box>
          <Box inline>{project.research_cost} THz</Box>
          <br />
          <Box inline bold>
            RAM Requirement:&nbsp;
          </Box>
          <Box inline>{project.ram_required} TB</Box>
          <br />
          <Box inline bold>
            Research Requirements:&nbsp;
          </Box>
          <Box inline>{project.research_requirements}</Box>
          <Box mb={1}>{project.description}</Box>
          <ProgressBar
            value={
              (project.research_progress || 0) /
              Math.max(project.research_cost || 1, 1)
            }
          >
            {Math.round(
              ((project.research_progress || 0) /
                Math.max(project.research_cost || 1, 1)) *
                100 *
                100,
            ) / 100}
            % ({Math.round((project.research_progress || 0) * 100) / 100}/
            {project.research_cost} THz)
          </ProgressBar>
        </Section>
      ))}
    </Section>
  );
};

const CompletedProjects = () => {
  const { act, data } = useBackend<Data>();
  const [searchCompleted, setSearchCompleted] = useState('');
  const [activeProjectsOnly, setActiveProjectsOnly] = useState(false);
  const fallbackCategories = Array.from(
    new Set(
      (data.completed_projects || [])
        .map((project) => project.category)
        .filter(Boolean),
    ),
  );
  const categories = data.categories?.length
    ? data.categories
    : fallbackCategories;
  const defaultCategory = fallbackCategories[0] || categories?.[0];
  const [selectedCategory, setCategory] = useState<string | undefined>(
    defaultCategory,
  );
  const activeCategory =
    selectedCategory && (categories || []).includes(selectedCategory)
      ? selectedCategory
      : defaultCategory;
  const hasActiveCategoryProjects = !!(data.completed_projects || []).some(
    (project) => project.category === activeCategory,
  );
  const filteredCompletedProjects = (data.completed_projects || []).filter(
    (project) => {
      if (searchCompleted) {
        const searchableString = String(project.name).toLowerCase();
        return searchableString.includes(searchCompleted.toLowerCase());
      }
      if (activeProjectsOnly && !project.can_be_run) {
        return false;
      }
      if (!activeCategory || !hasActiveCategoryProjects) {
        return true;
      }
      return project.category === activeCategory;
    },
  );

  return (
    <Section
      title="Completed Projects"
      buttons={
        <>
          <Button.Checkbox
            checked={activeProjectsOnly}
            onClick={() => setActiveProjectsOnly(!activeProjectsOnly)}
          >
            See Runnable Projects Only
          </Button.Checkbox>
          <Input
            value={searchCompleted}
            placeholder="Search.."
            onChange={(value) =>
              setSearchCompleted(typeof value === 'string' ? value : '')
            }
          />
        </>
      }
    >
      <Tabs>
        {(categories || []).map((category) => (
          <Tabs.Tab
            key={category}
            selected={!searchCompleted && activeCategory === category}
            onClick={() => setCategory(category)}
          >
            {category}
          </Tabs.Tab>
        ))}
      </Tabs>
      {!filteredCompletedProjects.length && (
        <Box color="average" bold>
          No completed upgrades found for the current filter.
        </Box>
      )}
      {filteredCompletedProjects.map((project) => (
        <Section
          key={project.name}
          title={
            <Box
              inline
              color={
                project.can_be_run
                  ? project.running
                    ? 'lightgreen'
                    : 'bad'
                  : 'lightgreen'
              }
            >
              {project.name} |{' '}
              {project.can_be_run
                ? project.running
                  ? 'Running'
                  : 'Not Running'
                : 'Passive'}
            </Box>
          }
          buttons={
            !!project.can_be_run && (
              <Button
                icon={project.running ? 'stop' : 'play'}
                color={project.running ? 'bad' : 'good'}
                onClick={() =>
                  act(project.running ? 'stop_project' : 'run_project', {
                    project_name: project.name,
                  })
                }
              >
                {project.running ? 'Stop' : 'Run'}
              </Button>
            )
          }
        >
          {!!project.can_be_run && (
            <Box bold>RAM Requirement: {project.ram_required} TB</Box>
          )}
          <Box mb={1}>{project.description}</Box>
        </Section>
      ))}
    </Section>
  );
};

const AbilityCharging = () => {
  const { act, data } = useBackend<Data>();
  const remainingCpu = Math.max(0, (1 - (data.used_cpu || 0)) * 100);

  return (
    <Section title="Ability Charging">
      {(data.chargeable_abilities || [])
        .filter((ability) => ability.uses < ability.max_uses)
        .map((ability) => (
          <Section
            key={ability.project_name}
            title={
              <Box inline>
                {ability.name} | Uses Remaining: {ability.uses}/
                {ability.max_uses}
              </Box>
            }
            buttons={
              <>
                <Box inline bold>
                  Assigned CPU:&nbsp;
                </Box>
                <NumberInput
                  {...percentInputProps}
                  unit="%"
                  value={(ability.assigned_cpu || 0) * 100}
                  minValue={0}
                  maxValue={remainingCpu + (ability.assigned_cpu || 0) * 100}
                  onChange={(value) =>
                    act('allocate_recharge_cpu', {
                      project_name: ability.project_name,
                      amount: Math.round((value / 100) * 100) / 100,
                    })
                  }
                />
              </>
            }
          >
            <ProgressBar
              value={(ability.progress || 0) / Math.max(ability.cost || 1, 1)}
            >
              {Math.round(
                ((ability.progress || 0) / Math.max(ability.cost || 1, 1)) *
                  100 *
                  100,
              ) / 100}
              % ({Math.round((ability.progress || 0) * 100) / 100}/
              {ability.cost} THz)
            </ProgressBar>
          </Section>
        ))}
    </Section>
  );
};

const NetworkingResources = () => {
  const { act, data } = useBackend<Data>();
  const amountOfCpu = (data.current_cpu || 0) * (data.max_cpu || 0);
  const humanOnly = !!data.human_only;
  const tooltipDisabled = humanOnly
    ? 'Locked by organics. Please request their assistance.'
    : undefined;

  return (
    <Section title="Computing Resources">
      <Section
        title="Networked Resources"
        buttons={
          <Button
            icon="trash"
            onClick={() => act('clear_ai_resources')}
            disabled={humanOnly}
            tooltip={tooltipDisabled}
          >
            Clear AI Resources
          </Button>
        }
      >
        <LabeledList>
          <LabeledList.Item label="CPU Capacity">
            <Stack align="center">
              <Stack.Item grow>
                <ProgressBar
                  minValue={0}
                  value={data.current_cpu || 0}
                  maxValue={1}
                >
                  {amountOfCpu.toFixed(1)} THz
                </ProgressBar>
              </Stack.Item>
              <Stack.Item>
                <NumberInput
                  {...percentInputProps}
                  width="60px"
                  unit="%"
                  value={(data.current_cpu || 0) * 100}
                  minValue={0}
                  maxValue={100}
                  onChange={(value) =>
                    act('set_cpu', {
                      amount_cpu: Math.round((value / 100) * 100) / 100,
                    })
                  }
                  disabled={humanOnly}
                />
              </Stack.Item>
              <Stack.Item>
                <Button
                  height={1.75}
                  icon="arrow-up"
                  onClick={() => act('max_cpu_assign')}
                  disabled={humanOnly}
                  tooltip={tooltipDisabled}
                >
                  Max
                </Button>
              </Stack.Item>
            </Stack>
          </LabeledList.Item>
          <LabeledList.Item label="RAM Capacity">
            <Stack align="center">
              <Stack.Item grow>
                <ProgressBar
                  minValue={0}
                  value={data.current_ram || 0}
                  maxValue={Math.max(data.max_ram || 0, 1)}
                >
                  {data.current_ram || 0} TB
                </ProgressBar>
              </Stack.Item>
              <Stack.Item>
                <Button
                  height={1.75}
                  icon="plus"
                  onClick={() => act('add_ram')}
                  disabled={humanOnly}
                  tooltip={tooltipDisabled}
                />
              </Stack.Item>
              <Stack.Item>
                <Button
                  height={1.75}
                  icon="minus"
                  onClick={() => act('remove_ram')}
                  disabled={humanOnly}
                  tooltip={tooltipDisabled}
                />
              </Stack.Item>
            </Stack>
          </LabeledList.Item>
        </LabeledList>
      </Section>
    </Section>
  );
};
