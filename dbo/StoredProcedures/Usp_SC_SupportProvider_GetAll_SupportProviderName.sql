  
CREATE PROCEDURE[dbo].[Usp_SC_SupportProvider_GetAll_SupportProviderName]     
-- =============================================     
-- Author: Shilpa   
-- Create date: 15-May-2024     
-- Description: Support Provider Name  List for Provider reg Autocomplete     
-- EXEC Command: Exec Usp_SC_SupportProvider_GetAll_SupportProviderName 'data'     
-- =============================================     
@SupportProviderName varchar(500)=NULL     
AS     
BEGIN     
 BEGIN TRY     
 IF(@SupportProviderName is not null and @SupportProviderName<>'')     
  BEGIN     
    SELECT DISTINCT spm.SupportProviderName As SupportProviderName,spm.SupportProviderID as SupportProviderID ,IsActive   
    FROM SupportProviderMaster  spm WITH (NOLOCK)    
    where spm.SupportProviderName like + @SupportProviderName + '%'   ORDER BY spm.SupportProviderName     
    OPTION (RECOMPILE);     
  END     
 ELSE     
  BEGIN     
   select Top 1 spm.SupportProviderName AS SupportProviderName,spm.SupportProviderID as SupportProviderID    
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

