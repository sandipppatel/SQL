

CREATE PROCEDURE [dbo].[usp_AI_IU_ResumeMatchRAGLog]    
/*  
-- =============================================  
-- Author     : Sunil JAdhav  
-- Create date: 28 Aug 2025  
-- Description: Insert into ResumeMatchRAGLog Table.  
-- EXEC [usp_AI_IU_ResumeMatchRAGLog]  
-- =============================================   
------------------------------------------------
DECLARE   
*/    
@RequirementID INT          = 0 ,  
@CandidateID   VARCHAR(MAX) = '',  
@Score         VARCHAR(MAX) = ''
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;

     DECLARE @UserID   INT   = 1560;  

     DECLARE @RequirementSourceID INT =(SELECT CASE WHEN CompanyID =1 THEN 2 
	                                                WHEN CompanyID =14 THEN 1 ELSE NULL END 
													FROM RequirementMaster WITH (NOLOCK) WHERE RequirementID =@RequirementID);        
            
			
			
			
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
  
  
      UPDATE ResumeMatchRAGLog  
               SET  
                   Score = x.Score,  
                   CreatedDate = GETDATE(),  
                   CreatedBy = @UserID  
             FROM  
             (  
                 SELECT @RequirementID AS RequirementID,  
                        CM.Data,  
                        CAST(SC.Data AS DECIMAL(5, 2)) AS Score  
                 FROM #CandidateIDs CM WITH (NOLOCK)  
                      INNER JOIN #Scores SC WITH (NOLOCK) ON SC.Id = CM.Id  
             ) X  
             WHERE X.Data = ResumeMatchRAGLog.CandidateID  
                   AND x.RequirementID = ResumeMatchRAGLog.RequirementID  
                   ;  
  
  
             ------100 already - 100 top camdodate -- 20 commmon update 80 uncommon  
  
  
             INSERT INTO ResumeMatchRAGLog  
             (RequirementID,  
              CandidateID,  
              Score,  
              RequirementSourceID, 
			  CreatedDate,
              CreatedBy  
             )  
                    SELECT @RequirementID,  
                           CM.Data,  
                           CAST(SC.Data AS DECIMAL(5, 2)),  
                           @RequirementSourceID,  
						   GETDATE(),
                           @UserID  
                    FROM #CandidateIDs CM WITH (NOLOCK)  
                         INNER JOIN #Scores SC WITH (NOLOCK) ON SC.Id = CM.Id  
                    WHERE NOT EXISTS  
                    (  
                        SELECT 1  
                        FROM ResumeMatchRAGLog WITH (NOLOCK)  
                        WHERE cm.Data = ResumeMatchRAGLog.CandidateID  
                              AND ResumeMatchRAGLog.RequirementID = @RequirementID  
                    );  
               
  
             --SELECT @CandidateID , @RequirementID   

             SET NOCOUNT OFF;  
         END TRY  
         BEGIN CATCH  
             EXEC dbo.uspErrorHandling;  
             SELECT 0;  
         END CATCH;  
     END;

GO

