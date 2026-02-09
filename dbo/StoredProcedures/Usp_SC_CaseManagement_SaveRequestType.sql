
CREATE PROCEDURE [dbo].[Usp_SC_CaseManagement_SaveRequestType]  
-- ================================================================================================                        
-- Author  :                        
-- Created on :                         
-- Description : Save Request Type                
-- Parameters :   
/*  
	EXEC [Usp_SC_CaseManagement_SaveRequestType]     
	@CompanyID = 1,  
	 @ClientID =4,          
	 @ID = 0,          
	 @Name ='Test',          
	 @EntityID =240,          
	 @IsActive = 1,          
	 @CreatedBy =1586, 
	 @AccessByRoles='1',
	 @AssignedTo='1081'  
*/  
                      
-- Update History :-                      
 -- Updated By: Hrishikesh Nangare                      
 -- Updated On: 29/11/2024                       
 -- Description: Added parameter @CompanyID - For company wise ticketing system   
 
 -- Updated By: Hrishikesh Nangare                      
 -- Updated On: 02/07/2025                      
 -- Description: Added USP_SC_CaseManagement_CreateTitle_Control procedure for adding dynamic controls.  
-- =================================================================================================  
 
 @CompanyID TINYINT=0,
 @ClientID INT,  
 @ID INT = 0,  
 @Name varchar(100),  
 @EntityID int,  
 @IsActive bit,  
 @CreatedBy int,  
 @AccessByRoles varchar(100),  
 @AssignedTo varchar(100)  
AS  
BEGIN 
	BEGIN TRAN  
	BEGIN TRY  
  
		-- SET NOCOUNT ON added to prevent extra result sets from  
		-- interfering with SELECT statements.  
		SET NOCOUNT ON;  
		DECLARE @RequestTypeID INT;
		IF(@ID = 0)  
		BEGIN    
			INSERT INTO [CaseManagementRequestType]  
				([CompanyID]
				,[EntityID]  
				,[Name]  
				,[IsActive]  
				,[CreatedBy]  
				,[CreatedOn]  
				,[AccessByRoles]  
				,[AssignedTo]  
				,[ClientID])  
			VALUES  
				(@CompanyID
				,@EntityID  
				,@Name  
				,@IsActive  
				,@CreatedBy  
				,GETDATE()  
				,@AccessByRoles  
				,@AssignedTo  
				,@ClientID )  
			SET @RequestTypeID = @@IDENTITY;  

			EXEC USP_SC_CaseManagement_CreateTitle_Control
			@ClientID=@ClientID,
			@EntityID=@EntityID,
			@RequestTypeID=@RequestTypeID,
			@CreatedBy= @CreatedBy

			SELECT @RequestTypeID AS RequestTypeID; 
		END  
		ELSE  
		BEGIN  
			UPDATE [CaseManagementRequestType]  
				SET [EntityID] = @EntityID  
				,[Name] = @Name  
				,[AccessByRoles] = @AccessByRoles  
				,[IsActive] = @IsActive  
				,[UpdatedBy] = @CreatedBy  
				,[UpdatedOn] = GETDATE()  
				,[AssignedTo] = @AssignedTo  
				,ClientID=@ClientID
			WHERE RequestTypeID = @ID  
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

