
CREATE PROCEDURE[Usp_SC_SupportProvider_GetAll_SupportProvider]     
-- =============================================     
-- Author: Aravindhan   
-- Create date: 24-OCT-2024     
-- Description: Support Provider      
-- EXEC Command: Exec [Usp_SC_SupportProvider_GetAll_SupportProvider]     
-- =============================================     
@SupportProviderName varchar(500)=NULL     
AS     
BEGIN     
 BEGIN TRY         
  BEGIN     
   select  spm.SupportProviderName AS SupportProviderName,
   spm.SupportProviderID as SupportProviderID    
   FROM SupportProviderMaster spm WITH (NOLOCK)     
   WHERE spm.IsActive = 1     
   OPTION (RECOMPILE);     
  END        
 END TRY     
 BEGIN CATCH     
  EXEC uspErrorHandling     
 END CATCH;     
END

GO

