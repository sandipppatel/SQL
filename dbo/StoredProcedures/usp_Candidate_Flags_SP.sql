CREATE PROCEDURE [usp_Candidate_Flags_SP] 
/*
Author		:	Nehal. T
Created ON.	:	20/08/2015
Description :	Candidate flag Details
Parameter	:	exec [usp_Candidate_Flags]  @CandidateID = 0,
				@FlagIDs = NULL, 
				@Comment = NULL)
*/
(@CandidateID INT = 0,
@FlagIDs VARCHAR(MAX) = NULL, 
@Comment VARCHAR(MAX) = NULL,
@CreatedOrModifiedBy INT = 0
)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
    
    DECLARE @min INT
    DECLARE @max INT
    DECLARE @FlagID INT
    DECLARE @tblFlagType TABLE
        (
          rowId INT,
          FlagID INT
        )

    INSERT INTO @tblFlagType
    SELECT *
    FROM DelimitedSplit8K(@FlagIDs, ',')

	delete from @tblFlagType where FlagID =0 or FlagID is null

    SELECT @min = MIN(rowid), @max = MAX(rowid)
    FROM @tblFlagType
    
    --SELECT @max = MAX(rowid)
    --FROM @tblFlagType

    DELETE FROM CandidateFlag
    WHERE CandidateID = @CandidateID 
	and FlagID<>12 --added by nikita -for RCI flag we are not displaying UI & handled in background so need to delete/update this flag 
      AND FlagID NOT IN
      (
        SELECT FlagID
        FROM @tblFlagType
      )

    WHILE (@min <= @max)
      BEGIN
        SELECT @FlagID = FlagID
        FROM @tblFlagType
        WHERE rowId = @min

        IF NOT EXISTS
          (
            SELECT CandidateID
            FROM CandidateFlag With(Nolock)
            WHERE FlagID = @FlagID
              AND CandidateID= @CandidateID
          )
          BEGIN		
			IF @FlagID=12 OR @FlagID = 21
				BEGIN
					IF NOT EXISTS
						  (
							SELECT CandidateID
							FROM CandidatePortal With(Nolock)
							WHERE PortalNameID= 19 -- career site
							  AND CandidateID= @CandidateID
						  )
					BEGIN
							INSERT INTO CandidatePortal(PortalNameID,PortalResumeID,CandidateID,CreatedBy,CreatedDate,DateOfReferral)
							VALUES(19,NULL,@CandidateID,55,GETDATE(),NULL)
					END
				END	  
			INSERT INTO CandidateFlag
						(
						  CandidateID,
						  FlagID,
						  Comment,
						  UserId
						)
				SELECT @CandidateID,
						   @FlagID,
						   ISNULL(@Comment,NULL),
						   @CreatedOrModifiedBy
			END
			If @FlagID = 18
			 BEGIN
				update CandidateFlag   set Comment=@Comment , UserId = @CreatedOrModifiedBy ,CreatedDate = GetDate() where CandidateID=@CandidateID AND  FlagID = 18
			 END
		update CandidateFlag   set Comment=@Comment where CandidateID=@CandidateID AND  FlagID in(2,3,5,8,9,11)
        SET @min = @min + 1
      END

    --SELECT 0 AS SUCCESS
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

