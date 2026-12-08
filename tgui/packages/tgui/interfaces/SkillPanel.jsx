import {
  Box,
  Button,
  LabeledList,
  ProgressBar,
  Section,
} from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';

const skillgreen = {
  color: 'lightgreen',
  fontWeight: 'bold',
};

const skillyellow = {
  color: '#FFDB58',
  fontWeight: 'bold',
};

export const SkillPanel = (props) => {
  const { act, data } = useBackend();
  const skills = data.skills || [];
  const competencies = data.competencies || [];
  return (
    <Window title="Manage Skills" width={600} height={600}>
      <Window.Content scrollable>
        <Section
          title="Competencies"
          buttons={
            <>
              <Button
                icon="check-double"
                color="good"
                content="Grant All"
                onClick={() => act('grant_all_competencies')}
              />
              <Button
                icon="trash"
                color="bad"
                content="Clear All"
                onClick={() => act('clear_competencies')}
              />
              <Button
                icon="rotate-left"
                content="Reset Practice"
                onClick={() => act('reset_practice')}
              />
            </>
          }
        >
          <LabeledList>
            {competencies.map((comp) => (
              <LabeledList.Item
                key={comp.id}
                label={
                  <Box inline bold textColor={comp.color}>
                    {comp.name}
                  </Box>
                }
                buttons={
                  <Button
                    selected={comp.owned}
                    icon={comp.owned ? 'check' : 'plus'}
                    content={comp.owned ? 'Trained' : 'Grant'}
                    onClick={() =>
                      act('toggle_competency', {
                        competency: comp.path,
                      })
                    }
                  />
                }
              >
                <Box color="label">
                  [{comp.tier_name}] {comp.desc}
                </Box>
                {!comp.owned && comp.practice_needed > 0 && (
                  <Box color="average">
                    Practice: {comp.practice} / {comp.practice_needed}
                  </Box>
                )}
              </LabeledList.Item>
            ))}
          </LabeledList>
        </Section>
        <Section title={data.playername || skills.playername}>
          <LabeledList>
            {skills.map((skill) => (
              <LabeledList.Item key={skill.name} label={skill.name}>
                <span style={skillyellow}>{skill.desc}</span>
                <br />
                <Level skill_lvl_num={skill.lvlnum} skill_lvl={skill.lvl} />
                <br />
                Total Experience: [{skill.exp} XP]
                <br />
                XP To Next Level:
                {skill.exp_req !== 0 ? (
                  <span>
                    [{skill.exp_prog} / {skill.exp_req}]
                  </span>
                ) : (
                  <span style={skillgreen}>[MAXXED]</span>
                )}
                <br />
                Overall Skill Progress: [{skill.exp} / {skill.max_exp}]
                <ProgressBar value={skill.exp_percent} color="good" />
                <br />
                <Button
                  content="Adjust Exp"
                  onClick={() =>
                    act('adj_exp', {
                      skill: skill.path,
                    })
                  }
                />
                <Button
                  content="Set Exp"
                  onClick={() =>
                    act('set_exp', {
                      skill: skill.path,
                    })
                  }
                />
                <Button
                  content="Set Level"
                  onClick={() =>
                    act('set_lvl', {
                      skill: skill.path,
                    })
                  }
                />
                <br />
                <br />
              </LabeledList.Item>
            ))}
          </LabeledList>
        </Section>
      </Window.Content>
    </Window>
  );
};

const Level = (props) => {
  const { skill_lvl_num, skill_lvl } = props;
  return (
    <Box inline>
      Level: [
      <Box inline bold textColor={`hsl(${skill_lvl_num * 50}, 50%, 50%)`}>
        {skill_lvl}
      </Box>
      ]
    </Box>
  );
};
