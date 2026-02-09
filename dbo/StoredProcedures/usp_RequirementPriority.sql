

CREATE PROCEDURE [usp_RequirementPriority] 
/*
	Author			: Nehal & Haresh & Nikita
	Created Date	:01-09-2015
	Description		: Updated the Priority to given a requirement ID
	Parameters		: ---------
*/
@RequirementID INT = NULL,
@Comments VARCHAR(max) = ''
AS
BEGIN
  BEGIN TRY

    SET NOCOUNT ON

    IF EXISTS
      (
        SELECT *
        FROM RequirementPriorityStartDate WITH (NOLOCK)
        WHERE RequirementID = @RequirementID          
      )
      BEGIN

	   UPDATE RequirementPriorityStartDate 
			 SET IsPriority=0,
				PriorityDateTo = GETDATE() 
			WHERE RequirementID=@RequirementID
				AND PriorityDateTo IS NULL
				AND IsPriority = 1

        INSERT INTO RequirementPriorityStartDate
                (
                  RequirementID,
                  Comments,
                  PriorityDateFrom,
                  PriorityDateTo,
                  IsPriority
                )
              VALUES
                (
                  @RequirementID,
                  @Comments,
                  GETDATE(),
                  NULL,
                  1
                )

      END
    ELSE
      BEGIN

       INSERT INTO RequirementPriorityStartDate
                (
                  RequirementID,
                  Comments,
                  PriorityDateFrom,
                  PriorityDateTo,
                  IsPriority
                )
              VALUES
                (
                  @RequirementID,
                  @Comments,
                  GETDATE(),
                  NULL,
                  1
                )

      END
 
    SELECT 1 AS SUCCESS

    SET NOCOUNT OFF

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
	SELECT 0 AS SUCCESS
  END CATCH;
END

GO

