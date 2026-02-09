
    
CREATE PROCEDURE [Usp_SC_CaseManagement_Iu_MasterList]    
-- =============================================            
-- Author:  Suchit Khunt            
-- Create date: 10-06-2024            
-- Description: Insert/Update Ticket Entity   

-- Update History :-                      
 -- Updated By: Hrishikesh Nangare                      
 -- Updated On: 29/11/2024                       
 -- Description: Added parameter @CompanyID - For company wise ticketing system.   
-- =============================================            
@CompanyID TINYINT = 0,
@MasterListID AS INT = 0,    
@ClientID INT,    
@Value VARCHAR(100),    
@SortOrder INT,    
@IsActive BIT,    
@CreatedBy INT,    
@For VARCHAR(50),    
@EntryTypeID INT = NULL,    
@Code VARCHAR(20) = '',    
@IsDefaultSelected BIT = NULL,    
@SubCode VARCHAR(100) = '',    
@DisplayName VARCHAR(250) = '',    
@ParentMasterListID INT = NULL,     
@CaseManagementTicketCategoryMasterID AS INT    
AS    
BEGIN    
		SET NOCOUNT ON;    
		BEGIN TRY    
			IF (@ParentMasterListID = 0)    
			BEGIN    
				SET @ParentMasterListID = NULL;    
			END    
    
			IF (@MasterListID = 0)    
			BEGIN    
				BEGIN TRANSACTION;    
				INSERT INTO CaseManagementMasterList (
					[CompanyID],
					[Name], 
					[value], 
					[SortOrder], 
					IsActive, 
					[CreatedBy], 
					[CreatedOn], 
					[EntryTypeID], 
					[ClientID], 
					Code, 
					IsDefaultSelected, 
					SubCode, 
					DisplayName, 
					ParentMasterListID, 
					[CaseManagementTicketCategoryMasterID])    
				VALUES (
					@CompanyID,
					@For, 
					@Value, 
					@SortOrder,
					@IsActive, 
					@CreatedBy, 
					GETDATE(), 
					@EntryTypeID, 
					@ClientID, 
					@Code, 
					@IsDefaultSelected, 
					@SubCode, 
					@DisplayName,
					@ParentMasterListID, 
					@CaseManagementTicketCategoryMasterID);    
				COMMIT TRANSACTION;    
				SET @MasterListID = IDENT_CURRENT('CaseManagementMasterList');    
			END    
			ELSE    
			BEGIN    
				BEGIN TRANSACTION;    
				UPDATE [CaseManagementMasterList]    
				SET [value] = @Value    
					,[SortOrder] = @SortOrder    
					,[IsActive] = @IsActive    
					,[UpdatedBy] = @CreatedBy    
					,[UpdatedOn] = GETDATE()    
					,[EntryTypeID] = @EntryTypeID    
					,Code = @Code    
					,IsDefaultSelected = @IsDefaultSelected    
					,SubCode = @SubCode    
					,DisplayName = @DisplayName    
					,ParentMasterListID = @ParentMasterListID    
					,CaseManagementTicketCategoryMasterID = @CaseManagementTicketCategoryMasterID 
					,ClientID=@ClientID
				WHERE MasterListID = @MasterListID    
				AND [Name] = @For;    
				COMMIT TRANSACTION;    
			END     
    
			SELECT @MasterListID;    
		END TRY    
		BEGIN CATCH    
			IF @@trancount > 0    
			ROLLBACK TRANSACTION;    
			EXEC uspErrorHandling;    
		END CATCH;    
		SET NOCOUNT OFF;    
END

GO

