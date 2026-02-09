
CREATE PROCEDURE [Usp_SC_Get_TotalCandidateCount]
-- =============================================
-- Author:		Aravindhan 
-- Create date:	28-Apr-2022
-- Description:	Get Total Candidate Count
--- EXEC Usp_SC_Get_TotalCandidateCount 3666,'Null'
--- EXEC Usp_SC_Get_CandidateMatches_CountForSources 3666,3426
-- =============================================

@RequirementID INT = 0,
@CandidateType VARCHAR(50) = Null
AS
	BEGIN
		BEGIN TRY
			SET NOCOUNT ON;	
			IF @RequirementID > 0
				BEGIN			
				DECLARE @PotentialMatches INT = 0;
				DECLARE @QualifiedSubmissions INT = 0;			
			
				SET 			
				@PotentialMatches = 
				ISNULL((SELECT COUNT(RSM.CandidateID)
				FROM ResumeMatch RSM WITH (NOLOCK)			
					WHERE RSM.RequirementID = @RequirementID),0)
			
				SET			
				@QualifiedSubmissions = 
				ISNULL((SELECT SUM(TotalSubmission)
				FROM vw_SC_TotalSubmission TSubmission WITH (NOLOCK)
					WHERE TSubmission.RequirementID = @RequirementID), 0)

				IF @CandidateType IS NOT NULL AND @CandidateType = 'PotentialMatches'
				BEGIN
					SELECT @PotentialMatches AS TotalCandidates
				END
				ELSE IF @CandidateType IS NOT NULL AND @CandidateType = 'QualifiedSubmission'
				BEGIN
					SELECT @QualifiedSubmissions AS TotalCandidates
				END
				ELSE
				BEGIN
					SELECT SUM(@PotentialMatches + @QualifiedSubmissions) AS TotalCandidates	
				END				
				END
		END TRY
	BEGIN CATCH
           EXEC uspErrorHandling;
      END CATCH
	END

GO

