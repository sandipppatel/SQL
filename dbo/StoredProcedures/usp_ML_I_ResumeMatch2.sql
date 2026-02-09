

CREATE PROCEDURE [usp_ML_I_ResumeMatch2]

/*
-- =============================================
-- Author: Sandip Patel
-- Create date: 09/26/2019
-- Description: Insert into ResumeMatch Table.
-- EXEC usp_ML_I_ResumeMatch
-- =============================================
Select * from ResumeMatch Where RequirementID	 = 62357
DECLARE 
*/
@RequirementID INT          = 0,
@CandidateID   VARCHAR(MAX) = '',
@Score         VARCHAR(MAX) = ''
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
		   DECLARE @UserID   INT    = 1582;
            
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

             UPDATE ResumeMatch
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
             WHERE X.Data = ResumeMatch.CandidateID
                   AND x.RequirementID = ResumeMatch.RequirementID
                   AND [Source] = 'R';


             ------100 already - 100 top camdodate -- 20 commmon update 80 uncommon


             INSERT INTO ResumeMatch
             (RequirementID,
              CandidateID,
              Score,
              [Source],
		    UserID
             )
                    SELECT top 100 @RequirementID,
                           CM.Data,
                           CAST(SC.Data AS DECIMAL(5, 2)),
                           'R',
					  @UserID
                    FROM #CandidateIDs CM WITH (NOLOCK)
                         INNER JOIN #Scores SC WITH (NOLOCK) ON SC.Id = CM.Id
                    WHERE NOT EXISTS
                    (
                        SELECT 1
                        FROM ResumeMatch WITH (NOLOCK)
                        WHERE cm.Data = ResumeMatch.CandidateID
                              AND ResumeMatch.RequirementID = @RequirementID
                    );

             --EXEC dbo.USP_ML_I_AssessmentWithEmail2
             --     @RequirementID;
             SELECT 1;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
             SELECT 0;
         END CATCH;
     END;

GO

