import { useState } from 'react';
import { useBackend } from 'tgui/backend';
import {
  Box,
  Button,
  NoticeBox,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';

import type { LibraryConsoleData } from '../types';

export function SkillBooks(props) {
  const { act, data } = useBackend<LibraryConsoleData>();
  const {
    can_print_skill_books,
    skeleton_crew,
    skill_books = [],
    war_declared,
  } = data;

  const [selectedId, setSelectedId] = useState('');
  const selectedBook =
    skill_books.find((book) => book.id === selectedId) || skill_books[0];

  return (
    <Stack vertical fill>
      {!can_print_skill_books && (
        <Stack.Item>
          <NoticeBox>
            Library authorization is required to print skill manuals.
          </NoticeBox>
        </Stack.Item>
      )}
      {!!war_declared && (
        <Stack.Item>
          <NoticeBox danger>
            Wartime protocol: library authorization and license fees are waived.
          </NoticeBox>
        </Stack.Item>
      )}
      {!war_declared && !!skeleton_crew && (
        <Stack.Item>
          <NoticeBox info>
            Skeleton crew protocol: library authorization and license fees are
            waived so any crew member can print and self-study skill manuals.
          </NoticeBox>
        </Stack.Item>
      )}
      <Stack.Item grow>
        <Section fill scrollable title="Skill Competency Manuals">
          <Tabs vertical>
            {skill_books.map((book) => {
              const selected = selectedBook?.id === book.id;
              return (
                <Tabs.Tab
                  className="candystripe"
                  selected={selected}
                  color={selected ? 'good' : undefined}
                  key={book.id}
                  onClick={() => setSelectedId(book.id)}
                >
                  <Stack justify="space-between" align="center">
                    <Stack.Item>
                      <Box inline bold textColor={book.color}>
                        {book.name}
                      </Box>{' '}
                      <Box inline color="label">
                        ({book.book_title})
                      </Box>
                    </Stack.Item>
                    <Stack.Item>
                      <Box color="label">
                        {book.tier_name} ·{' '}
                        {book.fee ? `${book.fee} cr` : 'Free'}
                      </Box>
                    </Stack.Item>
                  </Stack>
                </Tabs.Tab>
              );
            })}
          </Tabs>
        </Section>
      </Stack.Item>
      <Stack.Item>
        <Button
          fluid
          icon="book"
          fontSize="24px"
          lineHeight={2}
          textAlign="center"
          disabled={!can_print_skill_books || !selectedBook}
          onClick={() =>
            act('print_skill_book', { competency_id: selectedBook?.id })
          }
        >
          {selectedBook?.fee
            ? `Print Skill Book (${selectedBook.fee} cr)`
            : 'Print Skill Book'}
        </Button>
      </Stack.Item>
    </Stack>
  );
}
