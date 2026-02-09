
CREATE PROCEDURE [usp_AI_IU_ResumeMatchV3]  
  
/*  
-- =============================================  
-- Author     : Sunil JAdhav  
-- Create date: 01 March 2023  
-- Description: Insert into ResumeMatch Table.  
-- EXEC [usp_AI_IU_ResumeMatch]  
-- =============================================   
------------------------------------------------
DECLARE   
*/  
  
@RequirementID INT          = 0,  
@CandidateID   VARCHAR(MAX) = '',  
@Score         VARCHAR(MAX) = '',
@SourceID INT = 0
AS  
     BEGIN  
         BEGIN TRY  
             SET NOCOUNT ON;  
			DECLARE @RequirementSourceID  int  = 1

			IF EXISTS( SELECT 1 FROM AIDataLake.dbo.RequirementsMetadata RM WITH (NOLOCK) 
				INNER JOIN AIDataLake.dbo.SourceMaster SM WITH (NOLOCK) ON RM.SourceID = SM.SourceID
				Where SM.SourceName = 'SourceAbled' and RM.SourceID = @SourceID 
				and RequirementID = @RequirementID)
			BEGIN
				SET @RequirementSourceID = (Select  RequirementSourceID from RequirementSourceMaster WITH(NOLOCK) WHERE RequirementSource = 'SourceAbled')
			END
			ELSE IF EXISTS( SELECT 1 FROM AIDataLake.dbo.RequirementsMetadata RM WITH (NOLOCK) 
				INNER JOIN AIDataLake.dbo.SourceMaster SM WITH (NOLOCK) ON RM.SourceID = SM.SourceID
				Where SM.SourceName = 'SourcePros' and RM.SourceID = @SourceID 
				and RequirementID = @RequirementID)
			BEGIN
				SET @RequirementSourceID = (Select  RequirementSourceID from RequirementSourceMaster WITH(NOLOCK) WHERE RequirementSource = 'SourcePros')
			END

				DECLARE @UserID   INT    = 2100;  
              
				 IF OBJECT_ID('tempdb..#CandidateIDs') IS NOT NULL  
					 BEGIN  
						 DROP TABLE #CandidateIDs;  
					 END;  
				CREATE TABLE #CandidateIDs(ID int,  
							[DATA] int)  
  
				Insert into #CandidateIDs(ID, [DATA])  
					 SELECT ID,  
							DATA  
					 FROM Split(@CandidateID, ',') OPTION (MAXRECURSION 0)     
  
  
  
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
							   AND [Source] = 'R';  
  
  
						------100 already - 100 top camdodate -- 20 commmon update 80 uncommon  
			   
			 
  
					 INSERT INTO ResumeMatch  
					 (RequirementID,  
					  CandidateID,  
					  Score,  
					  [Source],  
					  UserID ,
					  RequirementSourceID
					 )  
							SELECT @RequirementID,  
								   CM.Data,  
								   CAST(SC.Data AS DECIMAL(5, 2)),  
								   'R',  
								   @UserID ,
								   @RequirementSourceID
							FROM #CandidateIDs CM WITH (NOLOCK)  
								 INNER JOIN #Scores SC WITH (NOLOCK) ON SC.Id = CM.Id  
							WHERE NOT EXISTS  
							(  
								SELECT 1  
								FROM ResumeMatch WITH (NOLOCK)  
								WHERE cm.Data = ResumeMatch.CandidateID  
									  AND ResumeMatch.RequirementID = @RequirementID  
							);  
					 EXEC dbo.USP_ML_I_AssessmentWithEmail  
						  @RequirementID;  
 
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

