
CREATE PROCEDURE[Usp_SC_SupportProvider_CheckOrganizationExists]  
-- =============================================  
-- Author:  Shilpa Kulkarni 
-- Create date: 14- May-2024  
-- Description: CompanyName Name List for Provider reg Autocomplete  
-- EXEC Command: Exec Usp_SC_SupportProvider_CheckOrganizationExists 'Animate Consulting'  
-- =============================================  
@OrganizationName VARCHAR(250) = NULL  
  
AS  
     BEGIN  
			     SET NOCOUNT ON;        
                 IF EXISTS ( SELECT 1  FROM SupportProviderMaster WITH (NOLOCK) WHERE SupportProviderName = @OrganizationName)                     
                     BEGIN  
                         SELECT 2;  
                     END;  
                 ELSE  
                     BEGIN  
                         SELECT 0;  
                     END;                      
     END;

GO

