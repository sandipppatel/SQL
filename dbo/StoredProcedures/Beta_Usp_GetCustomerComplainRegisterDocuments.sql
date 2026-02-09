CREATE PROCEDURE Beta_Usp_GetCustomerComplainRegisterDocuments   
-- =============================================                  
 --Author  : HARESH KYADA                  
 --Created On : 09/22/2017                  
 -- Description : Get All document  of dbo.CustomerComplainRegister                  
 --Parameters : Exec [Beta_Usp_GetCustomerComplainRegisterDocuments ]                   
                 
 -- =============================================  
 @CompanyID INT,    
    @CustomerComplainRegisterID INT    
   
AS    
BEGIN    
    SET NOCOUNT ON;    
    
    SELECT      
        CGD.ClientGeneralDocumentID,    
        CGD.FileDocument,    
        CGD.FileType,    
        CGD.FileExtension,    
        CGD.FileName,    
        CGD.Description,    
        CGD.CustomerComplainRegisterID,    
        CGD.CreatedDate,    
        CGD.DocumentType,    
        COUNT(1) OVER() AS TotalCount    
    FROM ClientGeneralDocument CGD WITH (NOLOCK)    
     WHERE CGD.CompanyID = @CompanyID    
      AND CGD.CustomerComplainRegisterID = @CustomerComplainRegisterID    
          
    ORDER BY CGD.CreatedDate DESC;    
END

GO

