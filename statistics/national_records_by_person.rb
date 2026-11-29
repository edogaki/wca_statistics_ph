require_relative "../core/statistic"

class NationalRecordsByPerson < Statistic
  def initialize
    @title = "National records count by person"
    @table_header = { "NRs" => :right, "Person" => :left }
  end

  def query
    <<-SQL
      SELECT
        nrs_count,
        CONCAT('[', person.name, '](https://www.worldcubeassociation.org/persons/', person.wca_id, ')') person_link
      FROM (
        SELECT
          person_id,
          SUM((
            IF(regional_single_record = 'NR', 1, 0)
            + IF(regional_average_record = 'NR', 1, 0)
            + IF(regional_single_record = 'AsR', 1, 0)
            + IF(regional_average_record = 'AsR', 1, 0)
            + IF(regional_single_record = 'WR', 1, 0)
            + IF(regional_average_record = 'WR', 1, 0)
          )) nrs_count
        FROM results
        WHERE regional_single_record = 'NR'
          OR regional_average_record = 'NR'
          OR regional_single_record = 'AsR'
          OR regional_average_record = 'AsR'
          OR regional_single_record = 'WR'
          OR regional_average_record = 'WR'
        GROUP BY person_id
      ) AS nrs_count_by_person
      JOIN persons person ON person.wca_id = person_id AND sub_id = 1 AND person.country_id = 'Philippines'
      ORDER BY nrs_count DESC, person.name
    SQL
  end
end
