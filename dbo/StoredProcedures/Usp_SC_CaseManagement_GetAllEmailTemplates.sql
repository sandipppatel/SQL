CREATE PROCEDURE [Usp_SC_CaseManagement_GetAllEmailTemplates]
-- ================================================================================================                                      
-- Author  : Hrishikesh Nangare                                     
-- Created on : 16/08/2024                                   
-- Description : Get All Email Templates                                  
-- Parameters : EXEC [Usp_SC_CaseManagement_GetAllEmailTemplates] 14,4, 0
    
-- Update History :                                   
 -- Updated By: Hrishikesh Nangare                                   
 -- Updated On: 4/12/2024                                    
 -- Description: added parameter @CompanyID - For company wise ticketing system.                                  
-- =================================================================================================
@CompanyID TINYINT = 0,
@ClientID INT,        
--@TenantMasterID INT = 0,  
@IsRangamUser AS BIT = 0   
AS
BEGIN
		BEGIN TRY                
		SET NOCOUNT ON; 

			DECLARE @ParentClientID INT = 0;
			DECLARE @TenantMasterID INT = 0;

			SELECT @ParentClientID = ParentClientID 
			FROM CaseManagementClient WITH(NOLOCK) 
			WHERE ClientID= @ClientID;

			SELECT @TenantMasterID = TenantMasterID 
			FROM TenantMaster WITH(NOLOCK) 
			WHERE ClientId = @ParentClientID 
			AND CaseManagementClientId = @ClientID
			--AND CompanyId = @CompanyID;

			SELECT CAST(TenantTemplateTxnId AS VARCHAR(10)) AS value, 
			CASE 
                WHEN ForInternalUser = 1 THEN 'Internal - ' + Title 
                ELSE 'External - ' + Title 
            END AS text
			FROM TenantTemplateTxn WITH(NOLOCK) 
			WHERE TenantMasterID = @TenantMasterID
		END TRY
		BEGIN CATCH
			EXEC uspErrorHandling  
		END CATCH
END

GO

