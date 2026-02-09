CREATE PROCEDURE [dbo].[Beta_Usp_Job_CandidateDuplicateProfile]     
--======================================================    
-- Author  : Sandip Patel  
-- Updated On : 30 Apr 2024    
-- Description : found candidate duplicate profile and update to CandidateDuplicateProfile  
-- Parameters : Exec [dbo].[Beta_Usp_Job_CandidateDuplicateProfile]     
/*----------------------------------------------------------------------------------------------------
Update History :-
----------------------------------------------------------------------------------------------------
SrNo.      UpdatedDate              UpdatedBy                  Description
1.         20-May-2025           	Ravisha                    Add CompanyID check when looking for Duplictes
----------------------------------------------------------------------------------------------------
*/ 
AS    
BEGIN    
 BEGIN TRY    
  BEGIN    
   SET NOCOUNT ON;     
     
     
  IF Object_ID('Tempdb..#CandList') IS NOT NULL  
  BEGIN  
   DROP TABLE #CandList  
  END  
  
  CREATE TABLE #CandList(ID INT IDENTITY(1,1) not null Primary Key, CandidateID INT)  
  
  ----------------------------------------------------------------------------------  
  INSERT INTO #CandList(CandidateID)  
  
  Select CM1.CandidateID from CandidateMaster CM1 Where Email IN (  
   select Email   FROM CandidateMaster CM WITH (NOLOCK)  WHERE CM1.companyid = CM.companyid AND Email IS NOT NULL and Email <> ''    
   AND NOT EXISTS(Select 1 from [dbo].[CandidateDuplicateProfile] C WITH(NOLOCK) WHERE C.CandidateID = CM.CandidateID)  
      Group by  Email Having Count(1) > 1)    
  UNION   
  
  Select CM1.CandidateID from CandidateMaster CM1 Where Email IN (  
   select AdditionalEmail   FROM CandidateAdditionalEmail CM WITH (NOLOCK)  WHERE CM1.companyid = CM.companyid AND AdditionalEmail IS NOT NULL and AdditionalEmail <> ''    
   AND NOT EXISTS(Select 1 from [dbo].[CandidateDuplicateProfile] C WITH(NOLOCK) WHERE C.CandidateID = CM.CandidateID)  
      Group by  AdditionalEmail Having Count(1) > 1)    
  
  --UNION   
  
  --Select CM1.CandidateID from vw_CandidateBasicSearch CM1 Where Mobile IN (  
  -- select Mobile   FROM CandidateMaster CM WITH (NOLOCK)  WHERE Mobile IS NOT NULL and Mobile <> ''    
  -- AND NOT EXISTS(Select 1 from [dbo].[CandidateDuplicateProfile] C WITH(NOLOCK) WHERE C.CandidateID = CM.CandidateID)  
  --    Group by  Mobile Having Count(1) > 1)    
  
  --UNION   
  
  --Select CM1.CandidateID from vw_CandidateBasicSearch CM1 Where Home IN (  
  -- select Home   FROM CandidateMaster CM WITH (NOLOCK)  WHERE Home IS NOT NULL and Home <> ''    
  -- AND NOT EXISTS(Select 1 from [dbo].[CandidateDuplicateProfile] C WITH(NOLOCK) WHERE C.CandidateID = CM.CandidateID)  
  --    Group by  Home Having Count(1) > 1)    
  
      
  --UNION   
  
  --Select CM1.CandidateID from vw_CandidateBasicSearch CM1 Where Work IN (  
  -- select Work   FROM CandidateMaster CM WITH (NOLOCK)  WHERE Work IS NOT NULL and Work <> ''    
  -- AND NOT EXISTS(Select 1 from [dbo].[CandidateDuplicateProfile] C WITH(NOLOCK) WHERE C.CandidateID = CM.CandidateID)  
  --    Group by  Work Having Count(1) > 1)   
  
          
  --UNION   
  
  --Select CM1.CandidateID from CandidateMaster CM1 Where SSN IN (  
  -- select SSN   FROM CandidateMaster CM WITH (NOLOCK)  WHERE SSN IS NOT NULL and SSN <> ''    
  -- AND NOT EXISTS(Select 1 from [dbo].[CandidateDuplicateProfile] C WITH(NOLOCK) WHERE C.CandidateID = CM.CandidateID)  
  --    Group by  SSN Having Count(1) > 1)    
  
  
  INSERT INTO [dbo].[CandidateDuplicateProfile]([CandidateID] , [IsDuplicate], [CompanyID] )  
  Select DISTINCT CandidateID,1,1 FROM  #CandList  
  
  
  
   SET NOCOUNT OFF;    
  END    
 END TRY    
    
 BEGIN CATCH    
  EXEC uspErrorHandling    
       
   IF OBJECT_ID('tempdb..#CandList') IS NOT NULL    
   BEGIN    
    DROP TABLE #CandList    
   END    
     
 END CATCH;    
END

GO

