

CREATE PROCEDURE [Usp_SC_CaseManagement_SaveRequestTypeControl]   
-- ================================================================================================            
-- Author  :          
-- Created on :             
-- Description : Save Request Type Control           
-- Parameters : EXEC [Usp_SC_CaseManagement_SaveRequestTypeControl]    

/*
	HISTOERY
	---
	Name	Date		Description
	----
	Suchit	11-07-24	RequiredValidationMessage added
*/
          
-- Update History :-        
	-- Updated By: Hrishikesh Nangare        
	-- Updated On: 2/12/2024         
	-- Description: added parameter @CompanyID - For company wise ticketing system.  
-- ================================================================================================= 

@CompanyID TINYINT=0,
@ID INT = 0,      
@RequestTypeTitleID int,      
@Label nvarchar(MAX),      
@Type varchar(50),      
@IsRequired bit,      
@DefaultValue nvarchar(100),      
@DataKey nvarchar(100),      
@IsActive bit,      
@AccessByRoles varchar(MAX),      
@ControlValidationRuleID smallint,      
@CreatedBy int,      
@Tooltip nvarchar(max),      
@MinLength smallint,       
@MaxLength smallint,      
@SortOrder smallint,    
@ClientID AS INT,  
@IsDisplay AS BIT = 0,  
@IsRenderOnSingleRow AS BIT = 0,
@RequiredValidationMessage AS NVARCHAR(1000)
AS      
BEGIN      
      
		BEGIN TRAN      
		BEGIN TRY      
			-- SET NOCOUNT ON added to prevent extra result sets from      
			-- interfering with SELECT statements.      
			SET NOCOUNT ON;      
      
			IF(@ID = 0)      
			BEGIN      
				IF (ISNULL(@Label, '') <> '')      
				BEGIN      
					IF EXISTS(SELECT RequestTypeControlID 
					FROM [CaseManagementRequestTypeControl] 
					WHERE RequestTypeTitleID = @RequestTypeTitleID AND Label = @Label)      
					BEGIN      
						RAISERROR ('Usp_SC_CaseManagement_SaveRequestTypeControl: %d: %s', 16, 1, -1, 'UNIQUE KEY constraint - Control already exist');      
					END      
				END      
              
			INSERT INTO [CaseManagementRequestTypeControl]      
			(      
				RequestTypeTitleID,      
				Label,      
				Type,      
				IsRequired,      
				DefaultValue,      
				DataKey,      
				IsActive,      
				AccessByRoles,      
				ControlValidationRuleID,      
				CreatedBy,      
				CreatedOn,      
				Tooltip,      
				MinLength,      
				MaxLength,      
				SortOrder,    
				ClientID,  
				IsDisplay,  
				IsRenderOnSingleRow ,
				RequiredValidationMessage   
			)      
			VALUES      
			(      
				@RequestTypeTitleID,      
				@Label,      
				@Type,      
				@IsRequired,      
				@DefaultValue,      
				@DataKey,      
				@IsActive,      
				@AccessByRoles,      
				@ControlValidationRuleID,      
				@CreatedBy,      
				GETDATE(),      
				@Tooltip,      
				@MinLength,       
				@MaxLength,      
				@SortOrder,    
				@ClientID ,  
				@IsDisplay,  
				@IsRenderOnSingleRow ,
				@RequiredValidationMessage
			)      
			SELECT @@IDENTITY      
			END      
			ELSE      
			BEGIN      
				UPDATE [CaseManagementRequestTypeControl] SET       
					RequestTypeTitleID=@RequestTypeTitleID,      
					Label=@Label,      
					Type=@Type,      
					IsRequired=@IsRequired,      
					DefaultValue=@DefaultValue,      
					DataKey=@DataKey,      
					IsActive=@IsActive,      
					AccessByRoles=@AccessByRoles,      
					ControlValidationRuleID=@ControlValidationRuleID,      
					UpdatedBy=@CreatedBy,      
					UpdatedOn=GETDATE(),      
					Tooltip=@Tooltip,      
					MinLength=@MinLength,       
					MaxLength=@MaxLength,      
					SortOrder=@SortOrder,    
					ClientID = @ClientID ,  
					IsDisplay = @IsDisplay,  
					IsRenderOnSingleRow = @IsRenderOnSingleRow  ,
					RequiredValidationMessage = @RequiredValidationMessage
				WHERE [CaseManagementRequestTypeControl].RequestTypeControlID = @ID      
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

