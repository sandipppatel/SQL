CREATE PROCEDURE [dbo].[Usp_SC_GetJobFitAnalysisDetails]           
/*          
Author  : Vishakha thorave          
Created ON. : 06/17/2025        
Description : Display Job Fit Analysis details      
Parameter : exec [Usp_SC_GetJobFitAnalysisDetails]  2787762, 129087	       
----------------------------------------------------------------------------------------------------*/                
@CandidateID INT = 0,      
@RequirementID  INT = 0      
AS          
          
BEGIN          
  BEGIN TRY          
    SET NOCOUNT ON          
	
 select       
  Qualification,    
  OverallScore,    
  Justification,  
  CASE   
        WHEN OverallFitness = 'Strong_Fit' THEN 'Strong Fit'  
        WHEN OverallFitness = 'Moderate_Fit' THEN 'Moderate Fit'  
        WHEN OverallFitness = 'Not_a_Fit' THEN 'Not Fit'  
  WHEN OverallFitness = 'Weak_Fit' THEN 'Weak Fit'    
        ELSE OverallFitness  
    END AS OverallFitness  
 from AIDataLake.dbo.JobFitAnalysis       
 where CandidateID=@CandidateID    
 and RequirementID = @RequirementID     
 

select 
	MP.MatchingParameters,
	JFT.Fitment,
	JFT.Comments 
from AIDataLake.dbo.JobFitAnalysis JF with(NOLOCK) 
	inner join AIDataLake.dbo.JobFitAnalysisTxn JFT with(NOLOCK) 
on JFT.JobFitAnalysisID = JF.JobFitAnalysisID 
	inner join AIDataLake.dbo.JobFitAnalysisMatchingParameters MP with(NOLOCK)  
on JFT.MatchingParameterId = MP.MatchingParameterId
	where JF.CandidateID=@CandidateID and JF.RequirementID = @RequirementID   
        
  END TRY          
  BEGIN CATCH          
    EXEC uspErrorHandling          
  END CATCH;          
END

GO

