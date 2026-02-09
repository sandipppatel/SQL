CREATE      PROCEDURE [dbo].[Beta_usp_Get_Candidate_PastEmployment]         
--Author  :Haresh Kyada        
--Created ON. :24/01/2019        
--Description :past Employment for individual candidate        
--Parameter  :exec [Beta_usp_Get_Candidate_PastEmployment] @CandidateID=278732       
  
  
---Updation By   - Ahishek Thakur on 8-Aug-2025  added Is currently working here property  
@CompanyID TINYINT = 0        
,@CandidatePastEmploymentID INT=0        
AS        
        
BEGIN        
  BEGIN TRY        
    SET NOCOUNT ON        
        
 IF(@CandidatePastEmploymentID<>0)        
  BEGIN        
   SELECT CandidatePastEmploymentID        
    ,EmployerName        
    ,StartDate= CONVERT(VARCHAR(10), startdate, 101)      
    ,EndDate=CONVERT(VARCHAR(10), EndDate, 101)        
    ,Comments
	,SourceHiringID
    ,Location    
 ,IsCurrentlyWorkingHere as IsCurrent    
    ,CandidateID        
    ,JobTitle        
    ,PastEmploymentDescription as CandidatePasteEmploymentDesc        
   FROM CandidatePastEmployment  WITH (NOLOCK)        
   WHERE CandidatePastEmploymentID= @CandidatePastEmploymentID        
     AND CompanyID=@CompanyID        
     AND IsActive=1        
     --AND IsActive = 0        
  END         
  END TRY        
  BEGIN CATCH        
    EXEC uspErrorHandling        
  END CATCH;        
END

GO

