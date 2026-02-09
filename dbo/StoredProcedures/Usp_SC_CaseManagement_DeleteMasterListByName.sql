

CREATE PROCEDURE [Usp_SC_CaseManagement_DeleteMasterListByName]
-- ================================================================================================                      
-- Author  : Haresh Kyada                      
-- Created on :                       
-- Description : Delete Master List by Name                 
-- Parameters : 
	/*
		EXEC [Usp_SC_CaseManagement_DeleteMasterListByName] 
		@CompanyID=2,
		@Name='',
		@ClientID=20
	*/              
                    
-- Update History :-                    
	-- Updated By: Hrishikesh Nangare                    
	-- Updated On: 28/11/2024                     
	-- Description: Added parameter @CompanyID - For company wise ticketing system  
	
	-- Updated By: Hrishikesh Nangare                    
	-- Updated On: 21/03/2025                    
	-- Description: Added parameter @CategoryID.
-- ================================================================================================= 
@CompanyID TINYINT=0,
@Name VARCHAR(100),
@ClientID INT=0,
@CategoryID INT=0
AS
BEGIN

	BEGIN TRAN
	BEGIN TRY
	
		-- SET NOCOUNT ON added to prevent extra result sets from
		-- interfering with SELECT statements.
		SET NOCOUNT ON;

		DECLARE @KeyID INT = 0
		SELECT @KeyID = MasterListID FROM CaseManagementMasterList
		WHERE [Name] = @Name 
		AND ClientID=@ClientID
		AND CaseManagementTicketCategoryMasterID = @CategoryID
		AND CompanyID=@CompanyID

		IF EXISTS (SELECT 1 
				FROM CaseManagementMasterListRequestTypeTxn 
				WHERE MasterListID = @KeyID AND CompanyID = @CompanyID)
		BEGIN
			DELETE FROM CaseManagementMasterListRequestTypeTxn 
			WHERE MasterListID = @KeyID 
			AND CompanyID=@CompanyID
		END

		DELETE FROM CaseManagementMasterList 
		WHERE [Name] = @KeyID
		
		COMMIT TRAN
		SELECT 1
	END TRY
    BEGIN CATCH
		ROLLBACK TRAN

		EXEC uspErrorHandling
		SELECT -1
	END CATCH
END

GO

