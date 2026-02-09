
CREATE PROCEDURE [dbo].[usp_AI_IU_ResumeMatchRartie]                
/*        
-- =============================================        
-- Author     : Namira Mujwar      
-- Create date: 01 June 2025        
-- Description: Insert into ResumeMatch Table.        
-- EXEC [usp_AI_IU_ResumeMatchRartie]       
  
-- SR No  Updated On      Updated By     Comment   
-- 1      16/09/2025      Kushal K P     Updated User ID and Source  
   
-- =============================================         
------------------------------------------------      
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
                   AND [Source] = 'AR';        
        
        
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
                           'AR',        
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
    --          EXEC dbo.USP_ML_AI_AssessmentWithEmail_Test   --   
    --               @RequirementID;        
       
    -- INSERT INTO ResumeMatchAssess(RequirementID,IsAssessAndEmail )        
   -- Select @RequirementID,0     --   
        
             SELECT @CandidateID , @RequirementID         
             SET NOCOUNT OFF;        
         END TRY        
         BEGIN CATCH        
             EXEC dbo.uspErrorHandling;        
             SELECT 0;        
         END CATCH;        
     END;

GO

