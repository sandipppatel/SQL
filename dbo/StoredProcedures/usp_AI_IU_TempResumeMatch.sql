

CREATE PROCEDURE [usp_AI_IU_TempResumeMatch]

/*
-- =============================================
-- Author     : Sunil JAdhav
-- Create date: 04 April 2023
-- Description: Insert into TempResumeMatch Table.
-- EXEC [usp_AI_IU_TempResumeMatch]
-- =============================================
DECLARE 
*/

@RequirementID INT          = 0,
@CandidateID   VARCHAR(MAX) = '',
@Score         VARCHAR(MAX) = ''
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
		   DECLARE @UserID   INT    = 1560;
            
             IF OBJECT_ID('tempdb..#CandidateIDs') IS NOT NULL
                 BEGIN
                     DROP TABLE #CandidateIDs;
                 END;
             SELECT ID,
                    DATA
             INTO #CandidateIDs
             FROM Split(@CandidateID, ',');
             IF OBJECT_ID('tempdb..#Scores') IS NOT NULL
                 BEGIN
                     DROP TABLE #Scores;
                 END;
             SELECT ID,
                    DATA
             INTO #Scores
             FROM Split(@Score, ',');

             UPDATE TempResumeMatch
               SET
                   Score = x.Score,
                   CreatedDate = GETDATE(),
			    UserID = @UserID
             FROM
             (
                 SELECT @RequirementID AS RequirementID,
                        CM.Data,
                        CAST(SC.Data AS DECIMAL(5, 2)) AS Score
                 FROM #CandidateIDs CM WITH (NOLOCK)
                      INNER JOIN #Scores SC WITH (NOLOCK) ON SC.Id = CM.Id
             ) X
             WHERE X.Data = TempResumeMatch.CandidateID
                   AND x.RequirementID = TempResumeMatch.RequirementID
                   AND [Source] = 'R';


             ------100 already - 100 top camdodate -- 20 commmon update 80 uncommon


             INSERT INTO TempResumeMatch
             (RequirementID,
              CandidateID,
              Score,
              [Source],
		    UserID
             )
                    SELECT @RequirementID,
                           CM.Data,
                           CAST(SC.Data AS DECIMAL(5, 2)),
                           'R',
					  @UserID
                    FROM #CandidateIDs CM WITH (NOLOCK)
                         INNER JOIN #Scores SC WITH (NOLOCK) ON SC.Id = CM.Id
                    WHERE NOT EXISTS
                    (
                        SELECT 1
                        FROM TempResumeMatch WITH (NOLOCK)
                        WHERE cm.Data = TempResumeMatch.CandidateID
                              AND TempResumeMatch.RequirementID = @RequirementID
                    );
             --EXEC dbo.USP_ML_I_AssessmentWithEmail
             --     @RequirementID;

			 --INSERT INTO ResumeMatchAssess(RequirementID,IsAssessAndEmail )
			 --Select @RequirementID,0

             SELECT @CandidateID , @RequirementID 
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
             SELECT 0;
         END CATCH;
     END;

GO

