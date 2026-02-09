CREATE PROCEDURE [usp_Candidate_JobTypeTypes] 
/*
Author		:	Nehal & Haresh & Nikita.
Updated ON.	:	20/08/2015
Description :	Insert/update Candidate JobType Details
Parameter	:	Exec [usp_Candidate_JobTypeTypes]  @CandidateID  = 0,
				@JobTypeIDs = NULL, 
*/
(@CandidateID INT = 0,
@JobTypeIDs VARCHAR(MAX) = NULL)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
    
    DECLARE @min INT
    DECLARE @max INT
    DECLARE @JobTypeID INT
    DECLARE @tblJobTypesType TABLE
        (
          rowId INT,
          JobTypeID INT
        )

 if(@JobTypeIDs is not null or @JobTypeIDs!='')
 begin
    INSERT INTO @tblJobTypesType
    SELECT * FROM DelimitedSplit8K(@JobTypeIDs, ',')
 end
    SELECT @min = MIN(rowid), @max = MAX(rowid)
    FROM @tblJobTypesType
    --SELECT @max = MAX(rowid)
    --FROM @tblJobTypesType

    DELETE FROM CandidateJobtypeTxn
    WHERE CandidateID = @CandidateID
      AND  NOT exists
      (
        SELECT 1 
        FROM @tblJobTypesType  Where JobTypeID = CandidateJobtypeTxn.JobTypeID
      )

    WHILE (@min <= @max)
      BEGIN
        SELECT @JobTypeID = JobTypeID
        FROM @tblJobTypesType
        WHERE rowId = @min

        IF NOT EXISTS
          (
            SELECT *
            FROM CandidateJobtypeTxn With(Nolock)
            WHERE JobTypeID = @JobTypeID
              AND CandidateID= @CandidateID
          )
          BEGIN
            INSERT INTO CandidateJobtypeTxn
                (
                  CandidateID,
                  JobTypeID
                )
            SELECT @CandidateID,
                   @JobTypeID
          END

        SET @min = @min + 1
      END

    SELECT 1 AS SUCCESS
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

