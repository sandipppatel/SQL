CREATE PROCEDURE [Usp_SC_JobSeeker_ProfileExists]
-- ================================================  
-- Author  : Haresh Kyada  
-- Create date : 15 SEPT 2022  
-- Description : Check the candidate profile exist in SA and SP chan,el  
-- EXEC Usp_SC_JobSeeker_ProfileExists 'haresh@rangam.com'  
-- ================================================   
@Email VARCHAR(255) = NULL   
AS  
BEGIN   
 BEGIN TRY  
 SET NOCOUNT ON;  
    
  IF EXISTS (SELECT CM.CandidateID FROM   CandidateMaster CM WITH(NOLOCK) WHERE CM.Email = @Email)  
   BEGIN  
   
      
    SELECT CM.CandidateID,  
    3 as TalentChannelID --SourcePros  
    FROM TalentArbor.Dbo.CandidateMaster CM WITH(NOLOCK) WHERE CM.Email = @Email  
   END  
          
  END TRY  
        BEGIN CATCH  
            EXEC uspErrorHandling;              
        END CATCH;     
END

GO

