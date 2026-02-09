CREATE PROCEDURE [usp_AI_IU_ResumeMatch_RA]

/*
-- =============================================
-- Author     : Sunil JAdhav
-- Create date: 22 -08 -2023
-- Description: Insert into ResumeMatch Table for Source RA 
-- EXEC [usp_AI_IU_ResumeMatch_RA]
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
				 CREATE TABLE #CandidateIDs(ID int,
                    [DATA] int)

			Insert into #CandidateIDs(ID, [DATA])
             SELECT ID,
                    DATA
             FROM Split(@CandidateID, ',')
			 OPTION (MAXRECURSION 0)   



             IF OBJECT_ID('tempdb..#Scores') IS NOT NULL
                 BEGIN
                     DROP TABLE #Scores;
                 END;
			CREATE TABLE #Scores(ID int,
                    [DATA] Decimal(5,2))

			Insert into #Scores(ID, [DATA])
             SELECT ID,
                    CAST([DATA] as Decimal(5,2)) as [DATA]
             FROM Split(@Score, ',')
			 OPTION (MAXRECURSION 0);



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
                   AND [Source] = 'RA';


             ------100 already - 100 top camdodate -- 20 commmon update 80 uncommon


             INSERT INTO ResumeMatch
             (RequirementID,
              CandidateID,
              Score,
              [Source],
		    UserID
             )
                    SELECT @RequirementID,
                           CM.Data,
                           CAST(SC.Data AS DECIMAL(5, 2)),
                           'RA',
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

