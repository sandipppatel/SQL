 
CREATE PROCEDURE [dbo].[USP_AI_Get_RecruiterAssessedCandidateList]    
-- =============================================    
-- Author      : Sunil Jadhav    
-- Create date : 22-08-2024    
-- Description : Get candidate list of open Requirement assessed stage     
-- exec dbo.[USP_AI_Get_RecruiterAssessedCandidateList]    
--   
-- Important:   
--Note : For UAT, the output will return only 1 CandidateID. When moving to production, please update the limit to 100 or as required.   
--   
--Change History        
--Sr,No         Name                   Date              CAB ID/Reason                                                 Changes         
-- 1       Kushal K P               29 APR 2025     Added CompanyID and SourceID to output                Added CompanyID  and SourceID in output 
-- 2       Kushal K P               03 MAY 2025	 	Added Cutoff based on weekday and time                Added Cutoff based on weekday and time
-- ==============================================    
-- DECLARE    
AS    
BEGIN    
	BEGIN TRY    
		-- SET NOCOUNT ON added to prevent extra result sets from    
		SET NOCOUNT ON;    
		IF OBJECT_ID('tempdb..#CandiList')Is not null    
		BEGIN    
			DROP Table #CandiList    
		END    

		         
		DECLARE @Now DATETIME = GETDATE();      
		DECLARE @CutoffDate DATETIME;      
				-- Set cutoff based on weekday and time      
		IF DATEPART(WEEKDAY, @Now) BETWEEN 2 AND 6 -- Monday to Friday      
			AND CAST(@Now AS TIME) BETWEEN '08:00:00' AND '17:30:00'      
				BEGIN      
					SET @CutoffDate = DATEADD(YEAR, -1, @Now);      
				END      
		ELSE      
				BEGIN      
					SET @CutoffDate =  DATEADD(YEAR, -3, @Now);  
				END      
     
       ;WITH CTE AS ( Select top 1000
		               Cm.CandidateID , Cm.CompanyID -- Added CompanyID here				    
                   from CandidateMaster CM WIth (NOLOCK)    
		         INNER JOIN candidateResume CR WIth (NOLOCK)ON CM.CandidateID=CR.CandidateID    
		         --Inner JOIN DisplayCandidateResume DCR WIth (NOLOCK) ON CM.CandidateID=DCR.CandidateID    
		         INNER JOIN Selection S WITH(NOLOCK) ON S.CandidateID=Cm.CandidateID	    
                 INNER JOIN SingleSelection SS WITH(NOLOCK) ON S.SelectionID=SS.SelectionID AND ActionID=1    
                 --INNER JOIN MultipleSelection MS WITH(NOLOCK) ON S.SelectionID=MS.SelectionID AND ActionTaken=1    
                 --INNER JOIN Requirementmaster RM WITH(NOLOCK) ON S.RequirementID=RM.RequirementID    
                 INNER JOIN requirementStatusTXN RST WITH(NOLOCK) ON S.RequirementID=RST.RequirementID      
             WHERE      
			    NOT Exists (SELECT 1 From AIDataLake.DBO.CandidateInformationMetaData CI WIth (NOLOCK) WHERE Cm.CandidateID = CI.CandidateID AND SourceID=1)    
			    AND NOT Exists (SELECT 1 From DBO.CandidateResumeAIParsedTxn PA WIth (NOLOCK) WHERE PA.CandidateID = CM.CandidateID)    
                --AND (DCR.HTMLResumeContent IS NOT NULL and  DCR.HTMLResumeContent <>'') 			    
                AND Cm.ProfileUpdatedOn >= @CutoffDate  
			    AND RST.StatusID  in (1,2,6,10,11,13,14 )    
           ORDER By Cm.ProfileUpdatedOn DESC    
		 )    
    
		 SELECT DISTINCT top 1 CTE.CandidateID  , CTE.CompanyID -- Added here   
			INTO #CandiList    
		 FROM CTE     
		 INNER JOIN DisplayCandidateResume DCR WIth (NOLOCK) ON CTE.CandidateID=DCR.CandidateID    
		     LEFT Join resumeMatch as rm with(nolock) on CTE.CandidateID = rm.CandidateID and Source <> 'R'
			 WHERE LEN([dbo].[Udf_SC_StripHTML](DCR.HTMLResumeContent)) > 250    

    
			Insert into DBO.CandidateResumeAIParsedTxn(CandidateID, IsUsedAI3)    
			Select distinct CandidateID, 1  from #CandiList    
     
		SELECT 
            CandidateID,   
            CompanyID,  
            CASE   
                WHEN CompanyID = 1 THEN 1  
                WHEN CompanyID = 14 THEN 2  
                ELSE NULL  
            END AS SourceID  
        FROM   
            #CandiList;  
  
        

			DROP TABLE #CandiList    
     
		SET NOCOUNT OFF;    
	END TRY    
	  BEGIN CATCH    
		EXEC dbo.uspErrorHandling    
	  END CATCH;    
END

GO

