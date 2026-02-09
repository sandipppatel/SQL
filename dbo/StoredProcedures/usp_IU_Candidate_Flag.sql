


CREATE PROCEDURE [usp_IU_Candidate_Flag] 
/*
Author		:	HARESH KYADA.
Created ON.	:	09/03/2016
Description :	Candidate flag Details
Parameter	:	exec [usp_IU_Candidate_Flag]  @CandidateID = 0,
				@FlagIDs = NULL, 
				
*/
(
@CandidateID INT = 0,
 @FlagID INT= 0,
 @Comment VARCHAR(MAX) = NULL)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON 
		IF(@CandidateID<>0 AND @FlagID<>0)
			BEGIN
			  
			  IF NOT EXISTS(SELECT 1 FROM CandidateFlag With(Nolock) WHERE FlagID = @FlagID
				  AND CandidateID= @CandidateID)
				BEGIN			  
					INSERT INTO CandidateFlag
							(
							  CandidateID,
							  FlagID,
							  Comment
							)
					VALUES(@CandidateID,@FlagID,@Comment)
				END
			END

    SELECT 0 AS SUCCESS

	SET NOCOUNT OFF
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

