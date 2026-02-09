 
 
CREATE PROCEDURE [dbo].[usp_ML_I_ResumeMatchforCandidate] 
-- ============================================= 
-- Author: Sandip Patel 
-- Create date: 12/12/2019 
-- Description: Insert into ResumeMatch Table. 
-- EXEC usp_ML_I_ResumeMatchforCandidate 
-- Change History     
--Sr,No         Name             Date              CAB ID/Reason                                                          Changes      
-- 1       Kushal K P          27/05/2025    added check for @candidateID to be int                               check for @candidateID to be int 
--
-- ============================================= 
@CandidateID INT  = '', 
@RequirementID	VARCHAR(max) = '', 
@Score	VARCHAR(max) = '' 
AS 
     BEGIN 
         BEGIN TRY 
             SET NOCOUNT ON; 
		   DECLARE @UserID INT  = 1560; 
             IF OBJECT_ID('tempdb..#RequirementIDs') IS NOT NULL 
			 BEGIN 
				DROP TABLE #RequirementIDs 
			 END 
		   SELECT ID, DATA INTO #RequirementIDs FROM Split(@RequirementID,','); 
 
    --         IF OBJECT_ID('tempdb..#CandidateIDs') IS NOT NULL 
			 --BEGIN 
				--DROP TABLE #CandidateIDs 
			 --END 
		  -- SELECT ID, DATA INTO #CandidateIDs FROM Split(@CandidateID,','); 
 
             IF OBJECT_ID('tempdb..#Scores') IS NOT NULL 
			 BEGIN 
				DROP TABLE #Scores 
			 END 
		   SELECT ID, DATA INTO #Scores FROM Split(@Score,','); 
           if (@CandidateID > 0 or @CandidateID is not NULL)
           BEGIN
 
		   BEGIN TRAN 
 
 
		   UPDATE ResumeMatch SET Score = x.Score, Userid = @UserID 
		    FROM ( 
		    SELECT @CandidateID as CandidateID, RM.Data RequirementID, Cast(SC.Data AS DECIMAL(5,2))as Score 
			 FROM  #RequirementIDs RM WITH(NOLOCK)  
				INNER JOIN #Scores SC WITH(NOLOCK) ON SC.Id = RM.Id 
				)X 
				Where X.CandidateID = ResumeMatch.CandidateID and x.RequirementID = ResumeMatch.RequirementID   
				AND [Source] = 'C' 
 
				 
		   INSERT INTO ResumeMatch(RequirementID, CandidateID, Score,[Source], UserID ) 
		   SELECT RM.Data, @CandidateID,  Cast(SC.Data AS DECIMAL(5,2)), 'C', @UserID 
			 FROM  #RequirementIDs RM WITH(NOLOCK)  
				INNER JOIN #Scores SC WITH(NOLOCK) ON SC.Id = RM.Id  
				Where NOT EXISTS(SELECT 1 FROM ResumeMatch  WITH(NOLOCK) WHERE  
				Rm.Data = ResumeMatch.RequirementID and ResumeMatch.CandidateID  = @CandidateID ) 
 
 
 
		   COMMIT TRAN	

           END  

 
 
		   Select 1 
             SET NOCOUNT OFF; 
         END TRY 
         BEGIN CATCH 
		  if @@TRANCOUNT > 0 
			 BEGIN 
				ROLLBACK TRAN 
	                EXEC dbo.uspErrorHandling; 
				 SELECT 0 
			 END 
         END CATCH; 
     END;

GO

