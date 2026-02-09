
CREATE PROCEDURE [Usp_SC_Get_SupportProviderNotesFiles]    
-- =============================================    
-- Author  : Ravisha    
-- Create date : 11 Oct 2024  
-- Description : Get All SupportProvider notes files by SupportProvidernotesid    
--Parameters : Exec [Usp_SC_Get_SupportProviderNotesFiles] 1    
-- =============================================    
@SupportProviderNotesID INT  = 0    
AS    
     BEGIN    
         SET NOCOUNT ON;    
         BEGIN TRY    
    IF @SupportProviderNotesID > 0  AND @SupportProviderNotesID IS NOT NULL    
    BEGIN    
   SELECT     
   CNFT.SupportProviderNotesFileTxnID    
   ,CNFT.SupportProviderNotesID    
   ,CNFT.FileName    
   ,CNFT.FileExtension    
   ,CNFT.FileContent    
   ,CNFT.IsActive    
   ,COUNT(1) OVER() AS TotalCount    
   FROM SupportProviderNotesFileTxn CNFT WITH(NOLOCK)    
   WHERE CNFT.SupportProviderNotesID = @SupportProviderNotesID    
   --ORDER BY CNFT.CompanyNotesFileTxnID DESC    
     END;    
         END TRY    
         BEGIN CATCH    
             EXEC dbo.uspErrorHandling;    
         END CATCH;    
     END;

GO

