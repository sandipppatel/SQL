CREATE PROCEDURE [Beta_usp_CheckIfCandExistsForSameReq] 
--======================================================
--	Author		: Ravisha Joshi
--	Updated On	: 2 Apr 2024
--	Description	: Check if the candidate(s) exist for same requirement as the candidate into 
--					which it is being merged
--	Parameters	: 
/*			 @CandidateId	INT	= 0,
			 @MergeCandidateIds	VARCHAR(100)  = 0

		  Exec  : [Beta_usp_CheckIfCandExistsForSameReq] 1, '2,3' 
--==================================================================*/
 @CandidateId	INT	= 0,
 @MergeCandidateIds	VARCHAR(100)  = 0
AS
BEGIN
	BEGIN TRY
		BEGIN
			SET NOCOUNT ON;		
			
  			IF OBJECT_ID('tempdb..#MergedCandidate') IS NOT NULL
  				BEGIN
  					DROP TABLE #MergedCandidate
  				END  
			IF OBJECT_ID('tempdb..#CandidateReq') IS NOT NULL
  				BEGIN
  					DROP TABLE #CandidateReq
  				END  					 
		
  			CREATE TABLE #MergedCandidate(CandidateID INT)
			CREATE TABLE #CandidateReq(RequirementID INT)

			IF(@MergeCandidateIds IS NOT NULL AND @MergeCandidateIds <> '')
			BEGIN
				INSERT INTO #MergedCandidate 
				SELECT CASE WHEN data IS NOT NULL AND data <> '' THEN data ELSE NULL END
				 FROM dbo.Split(@MergeCandidateIds,',')
			END
			
			IF EXISTS(SELECT 1 FROM Selection S WITH(NOLOCK)
						INNER JOIN SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
						 WHERE CandidateID = @CandidateID AND SS.ActionID > 2)
			BEGIN
				INSERT INTO #CandidateReq
				SELECT RequirementID
				FROM Selection S WITH(NOLOCK) 
				INNER JOIN SingleSelection SS WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
						 WHERE CandidateID = @CandidateID AND SS.ActionID > 2
			END

  			IF EXISTS (SELECT 1 FROM #MergedCandidate)
			BEGIN
				DECLARE @OldCandidate INT, @Count	INT

				IF ((SELECT COUNT(1) FROM #MergedCandidate) >= 2)
				BEGIN
					IF ((SELECT COUNT(1) FROM #MergedCandidate MC 
						INNER JOIN Selection S WITH(NOLOCK)	ON S.CandidateId = MC.CandidateID
						INNER JOIN SingleSelection SS WITH(NOLOCK)	ON SS.SelectionID = S.SelectionID						
						WHERE SS.ActionID > 2
						GROUP BY requirementid
						HAVING COUNT(1) > 1) > 1)
					BEGIN
						SELECT 1;
						RETURN;
					END
				END		

				-- Get the first CandidateID from #MergedCandidate
				SELECT TOP 1 @OldCandidate = CandidateID
				FROM #MergedCandidate

				-- Loop until all candidates are processed
				WHILE @@ROWCOUNT > 0
				BEGIN	
					--update Selection table
					IF EXISTS (SELECT 1 FROM Selection S WITH (NOLOCK) 
								INNER JOIN #CandidateReq CR ON S.RequirementID = CR.RequirementID
								INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
								 WHERE CandidateID = @OldCandidate AND SS.ActionID > 2)
					BEGIN			
						SELECT 2;
						RETURN;					
					END			
					-- Get the next CandidateID from #MergedCandidate
					DELETE FROM #MergedCandidate WHERE CandidateID = @OldCandidate
					SELECT TOP 1 @OldCandidate = CandidateID
					FROM #MergedCandidate
				END

			END
			
			DROP TABLE #MergedCandidate		
			SELECT 0
			SET NOCOUNT OFF;
		END
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling		
		 
		IF OBJECT_ID('tempdb..#MergedCandidate') IS NOT NULL
		BEGIN
			DROP TABLE #MergedCandidate
		END
		IF OBJECT_ID('tempdb..#CandidateReq') IS NOT NULL
		BEGIN
			DROP TABLE #CandidateReq
		END
		
	END CATCH;
END

GO

