CREATE PROCEDURE [Usp_SC_CaseManagement_SaveRequestTypeTitle]
   
-- ================================================================================================          
-- Author  :        
-- Created on :           
-- Description : Save Request Type Title          
-- Parameters : EXEC [Usp_SC_CaseManagement_SaveRequestTypeTitle]             

 -- Update History :-        
 -- Updated By: Hrishikesh Nangare        
 -- Updated On: 2/12/2024         
 -- Description: added parameter @CompanyID - For company wise ticketing system.   
-- ================================================================================================= 
 @CompanyID TINYINT = 0,
 @ID INT = 0,  
 @RequestTypeID INT,  
 @Name varchar(100),  
 @SortOrder int=0,  
 @IsActive bit,  
 @CreatedBy int,  
 @AccessByRoles varchar(max) = NULL,
 @ClientID AS INT
AS  
BEGIN    
		BEGIN TRAN  
		BEGIN TRY  
		-- SET NOCOUNT ON added to prevent extra result sets from  
		-- interfering with SELECT statements.  
		SET NOCOUNT ON;  
  
		IF(@ID = 0)  
		Begin  
			INSERT INTO [CaseManagementRequestTypeTitle]  
			(  
				CompanyID,
				RequestTypeID,   
				Name,   
				CreatedBy,   
				CreatedOn,   
				IsActive,   
				AccessByRoles,   
				SortOrder,
				ClientID
			)  
			VALUES  
			(  
				@CompanyID,
				@RequestTypeID, 
				@Name, 
				@CreatedBy,
				GETDATE(), 
				@IsActive,
				@AccessByRoles,
				@SortOrder,
				@ClientID 
			)  
			SELECT @@IDENTITY  
		END  
		ELSE  
		BEGIN  
			UPDATE [CaseManagementRequestTypeTitle] SET   
				RequestTypeID = @RequestTypeID,   
				Name = @Name,   
				[UpdatedOn] = @CreatedBy,   
				CreatedOn = GETDATE(),   
				IsActive = @IsActive,   
				AccessByRoles = @AccessByRoles,   
				SortOrder = @SortOrder,
				ClientID = @ClientID  
			WHERE RequestTypeTitleID = @ID  
			SELECT @ID  
		END  
  
		COMMIT TRAN    
		END TRY  
		BEGIN CATCH  
			ROLLBACK TRAN  
			EXEC uspErrorHandling  
		END CATCH  
  
END

GO

