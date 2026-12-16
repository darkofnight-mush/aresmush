module AresMUSH
  module Chronicles

    # ============================================================
    # CHRONICLES CHARACTER PERSISTENCE
    # ============================================================
    #
    # PURPOSE:
    #
    # Stores persistent mechanical information associated with a
    # native Ares character.
    #
    # This model uses the standard Ares ObjectModel and Ohm
    # persistence infrastructure. Chronicles does not require
    # modifications to the Ares engine or additional database
    # dependencies.
    #
    # STORED DATA:
    #
    # The chronicles hash contains character-specific mechanical
    # information, including permanent statistics, specialties,
    # active modifiers, and modifier history.
    #
    # Future mechanical systems may extend this stored data.
    #
    # DESIGN DECISIONS:
    #
    # - Associate records with native Ares character IDs.
    # - Use normal Ohm retrieval and persistence operations.
    # - Create mechanical records when first needed.
    # - Never delete records automatically during retrieval.
    # - Keep mechanical persistence independent of FS3.
    #
    # DUPLICATE RECORDS:
    #
    # Normally, each character has one ChroniclesChar record.
    #
    # If multiple records are found, do not arbitrarily select
    # one or delete the others. They may contain different
    # mechanical information or historical transactions.
    #
    # Duplicate records require explicit administrative review.
    #
    # CONCURRENCY:
    #
    # Chronicles follows the standard Ares command execution
    # model and native Ohm persistence conventions.
    #
    # This model does not introduce independent database locks
    # or guarantee transaction isolation across external
    # processes or background workers.
    #
    # ============================================================

    class ChroniclesChar < Ohm::Model
      include ObjectModel

      attribute :chronicles, :type => DataType::Hash, :default => {}

      reference :character, "AresMUSH::Character"
      index :character

      # Raised when a character has multiple mechanical records.
      # The records themselves are preserved for staff review.

      class DuplicateRecordError < StandardError
      end

      # Retrieve or initialize a character's mechanical record.
      #
      # This method may create a missing record, but it never
      # deletes or reconciles existing records.

      def self.for_char(char)
        return nil unless char

        matches = ChroniclesChar.find(
          character_id: char.id
        ).to_a

        if matches.size > 1
          ids = matches.map(&:id).join(", ")

          raise DuplicateRecordError,
            "Multiple Chronicles records exist for " \
            "#{char.name} (character ID #{char.id}). " \
            "Record IDs: #{ids}. " \
            "Staff review is required. No records were deleted."
        end

        return matches.first if matches.size == 1

        ChroniclesChar.create(character: char)
      end

      # ============================================================
      # CHARACTER DATA MUTATION
      # ============================================================
      #
      # Provides a common write interface for mechanical systems.
      #
      # EXAMPLE:
      #
      #   ChroniclesChar.mutate(char) do |data|
      #     data["strength"] = 3
      #   end
      #
      # The supplied block receives a working copy of the character's
      # mechanical data. If the block completes successfully, the
      # updated data is saved through native Ohm persistence.
      #
      # The block's return value is returned to the caller after
      # the save completes.
      #
      # If the block raises an exception, the save is not attempted.
      #
      # DESIGN DECISIONS:
      #
      # - Keep mechanical writes centralized.
      # - Preserve the existing character data format.
      # - Preserve native Ares and Ohm persistence conventions.
      # - Copy nested data so unsuccessful mutations do not alter
      #   the original in-memory record.
      # - Leave mechanical validation to the calling subsystem.
      #
      # LIMITATIONS:
      #
      # This is a shared mutation interface, not an isolated
      # database transaction. It follows Ares's ordinary synchronous
      # command execution model.
      #
      # Do not perform asynchronous operations, external side
      # effects, or nested character mutations inside the block.
      #
      # ============================================================

      def self.mutate(char)
        raise ArgumentError, "A character is required." unless char

        unless block_given?
          raise ArgumentError, "A mutation block is required."
        end

        record = for_char(char)

        # Mechanical data consists of ordinary serializable values.
        # A deep copy also protects nested specialties and histories.

        data = Marshal.load(
          Marshal.dump(record.chronicles || {})
        )

        result = yield data

        record.update(chronicles: data)

        result
      end

    end
  end
end
