-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[USP_SC_CaseManagement_CreateTitle_Control]
-- ================================================================================================                        
-- Author  :                        
-- Created on :                         
-- Description : Create Title Control              
-- Parameters :   
/*  
	EXEC [USP_SC_CaseManagement_CreateTitle_Control] 
	 @ClientID =4,                   
	 @EntityID =240,          
	 @RequestTypeID = 1,          
	 @CreatedBy =1586  
*/  
                      
-- Update History :-                      
 -- Updated By:                      
 -- Updated On:                      
 -- Description:    
  
-- =================================================================================================  
@ClientID AS INT,
@EntityID AS INT,
@RequestTypeID AS INT,
@CreatedBy AS INT
AS
BEGIN
	BEGIN TRAN  
	BEGIN TRY 
		DECLARE @RequestTypeTitleID as int

		--DECLARE RequestType_Cursor CURSOR
	--FOR select RequestTypeID from [dbo].[CaseManagementRequestType] where clientID=@ClientID and EntityID=@EntityID
	--open RequestType_Cursor
	--FETCH NEXT FROM RequestType_Cursor
	--INTO @RequestTypeID
	--WHILE @@FETCH_STATUS = 0
	--Begin
	--	insert into [CaseManagementRequestTypeTitle] (RequestTypeID,[Name],CreatedBy,CreatedOn,IsActive,AccessByRoles,SortOrder,UpdatedBy,UpdatedOn,ClientID)
	--	select @RequestTypeID RequestTypeID,'General Information'[Name],@CreatedBy CreatedBy,getdate() CreatedOn,'1' IsActive,null AccessByRoles,'1'SortOrder,null UpdatedBy,null UpdatedOn,@ClientID ClientID
	--	FETCH NEXT FROM RequestType_Cursor
	--	INTO @RequestTypeID
	--end
	--CLOSE RequestType_Cursor
	--DEALLOCATE RequestType_Cursor

	-- Insert into CaseManagementRequestTypeTitle only if it doesn't exist

		IF NOT EXISTS (
			SELECT 1 FROM [CaseManagementRequestTypeTitle] WHERE RequestTypeID = @RequestTypeID
		)
		BEGIN
			INSERT INTO [CaseManagementRequestTypeTitle] (
				RequestTypeID,
				[Name],
				CreatedBy,
				CreatedOn,
				IsActive,
				AccessByRoles,
				SortOrder,
				UpdatedBy,
				UpdatedOn,
				ClientID
			)
			VALUES (
				@RequestTypeID,
				'General Information',
				@CreatedBy,
				GETDATE(),
				1,
				NULL,
				1,
				NULL,
				NULL,
				@ClientID
			)
		END

		SET @RequestTypeTitleID = @@IDENTITY; 

		IF OBJECT_ID('tempdb..#TblTypeTitleID') IS NOT NULL DROP TABLE #TblTypeTitleID
			
		Create table #TblTypeTitleID (ID Int)
			
		insert into #TblTypeTitleID (ID) 
		select RequestTypeTitleID 
		from CaseManagementRequestTypeTitle 
		where ClientID=@ClientID 
		and RequestTypeID=@RequestTypeID 
		--in (select RequestTypeid from CaseManagementRequestType where EntityID=@EntityID and ClientID=@ClientID)

		DECLARE RequestTypeTitle_Cursor CURSOR
		FOR SELECT ID from #TblTypeTitleID
		OPEN RequestTypeTitle_Cursor
		FETCH NEXT FROM RequestTypeTitle_Cursor
		INTO @RequestTypeTitleID
		WHILE @@FETCH_STATUS = 0
			Begin  
				Insert into CaseManagementRequestTypeControl (RequestTypeTitleID,[Label],[Type],IsRequired,DefaultValue,DataKey,IsActive,AccessByRoles,ControlValidationRuleID,CreatedBy,
				CreatedOn,UpdatedBy,UpdatedOn,Tooltip,MinLength,[MaxLength],SortOrder,ClientID,IsDisplay,IsRenderOnSingleRow,RequiredValidationMessage)
				select @RequestTypeTitleID RequestTypeTitleID,'First Name' [Label],'TEXT' [Type],1 IsRequired,null DefaultValue,null DataKey,1 IsActive,null AccessByRoles
				,null ControlValidationRuleID,@CreatedBy CreatedBy,getdate() CreatedOn,null UpdatedBy,null UpdatedOn,'Type your first name' Tooltip,null [MinLength],null [MaxLength]
				,1 SortOrder,@ClientID ClientID,1 IsDisplay,0 IsRenderOnSingleRow,'First name is required. Please enter your first name.' RequiredValidationMessage	
			
				Insert into CaseManagementRequestTypeControl (RequestTypeTitleID,[Label],[Type],IsRequired,DefaultValue,DataKey,IsActive,AccessByRoles,ControlValidationRuleID,CreatedBy,
				CreatedOn,UpdatedBy,UpdatedOn,Tooltip,MinLength,[MaxLength],SortOrder,ClientID,IsDisplay,IsRenderOnSingleRow,RequiredValidationMessage)
				select @RequestTypeTitleID RequestTypeTitleID,'Last Name' [Label],'TEXT' [Type],1 IsRequired,null DefaultValue,null DataKey,1 IsActive,null AccessByRoles
				,null ControlValidationRuleID,@CreatedBy CreatedBy,getdate() CreatedOn,null UpdatedBy,null UpdatedOn,'Type your last name' Tooltip,null [MinLength],null [MaxLength]
				,2 SortOrder,@ClientID ClientID,1 IsDisplay,0 IsRenderOnSingleRow,'Last name is required. Please enter your last name.' RequiredValidationMessage

				Insert into CaseManagementRequestTypeControl (RequestTypeTitleID,[Label],[Type],IsRequired,DefaultValue,DataKey,IsActive,AccessByRoles,ControlValidationRuleID,CreatedBy,
				CreatedOn,UpdatedBy,UpdatedOn,Tooltip,MinLength,[MaxLength],SortOrder,ClientID,IsDisplay,IsRenderOnSingleRow,RequiredValidationMessage)
				select @RequestTypeTitleID RequestTypeTitleID,'Email' [Label],'TEXT' [Type],1 IsRequired,null DefaultValue,null DataKey,1 IsActive,null AccessByRoles
				,null ControlValidationRuleID,@CreatedBy CreatedBy,getdate() CreatedOn,null UpdatedBy,null UpdatedOn,'Your email id' Tooltip,null [MinLength],null [MaxLength]
				,3 SortOrder,@ClientID ClientID,1 IsDisplay,0 IsRenderOnSingleRow,'Email is required. Please enter your email.' RequiredValidationMessage

				Insert into CaseManagementRequestTypeControl (RequestTypeTitleID,[Label],[Type],IsRequired,DefaultValue,DataKey,IsActive,AccessByRoles,ControlValidationRuleID,CreatedBy,
				CreatedOn,UpdatedBy,UpdatedOn,Tooltip,MinLength,[MaxLength],SortOrder,ClientID,IsDisplay,IsRenderOnSingleRow,RequiredValidationMessage)
				select @RequestTypeTitleID RequestTypeTitleID,'Phone' [Label],'TEXT' [Type],0 IsRequired,null DefaultValue,null DataKey,1 IsActive,null AccessByRoles
				,null ControlValidationRuleID,@CreatedBy CreatedBy,getdate() CreatedOn,null UpdatedBy,null UpdatedOn,'Your phone number' Tooltip,null [MinLength],null [MaxLength]
				,4 SortOrder,@ClientID ClientID,1 IsDisplay,0 IsRenderOnSingleRow,'Phone is required. Please, enter your Phone.' RequiredValidationMessage

				Insert into CaseManagementRequestTypeControl (RequestTypeTitleID,[Label],[Type],IsRequired,DefaultValue,DataKey,IsActive,AccessByRoles,ControlValidationRuleID,CreatedBy,
				CreatedOn,UpdatedBy,UpdatedOn,Tooltip,MinLength,[MaxLength],SortOrder,ClientID,IsDisplay,IsRenderOnSingleRow,RequiredValidationMessage)
				select @RequestTypeTitleID RequestTypeTitleID,'Zipcode' [Label],'TEXT' [Type],0 IsRequired,null DefaultValue,null DataKey,1 IsActive,null AccessByRoles
				,null ControlValidationRuleID,@CreatedBy CreatedBy,getdate() CreatedOn,null UpdatedBy,null UpdatedOn,null Tooltip,null [MinLength],null [MaxLength]
				,5 SortOrder,@ClientID ClientID,1 IsDisplay,0 IsRenderOnSingleRow,null RequiredValidationMessage
			
				Insert into CaseManagementRequestTypeControl (RequestTypeTitleID,[Label],[Type],IsRequired,DefaultValue,DataKey,IsActive,AccessByRoles,ControlValidationRuleID,CreatedBy,
				CreatedOn,UpdatedBy,UpdatedOn,Tooltip,MinLength,[MaxLength],SortOrder,ClientID,IsDisplay,IsRenderOnSingleRow,RequiredValidationMessage)
				select @RequestTypeTitleID RequestTypeTitleID,'Preferred communication method' [Label],'RADIOLIST' [Type],1 IsRequired,null DefaultValue,'PrefferedCommunication' DataKey,1 IsActive,null AccessByRoles
				,null ControlValidationRuleID,@CreatedBy CreatedBy,getdate() CreatedOn,null UpdatedBy,null UpdatedOn,null Tooltip,null [MinLength],null [MaxLength]
				,6 SortOrder,@ClientID ClientID,1 IsDisplay,1 IsRenderOnSingleRow,null RequiredValidationMessage

				Insert into CaseManagementRequestTypeControl (RequestTypeTitleID,[Label],[Type],IsRequired,DefaultValue,DataKey,IsActive,AccessByRoles,ControlValidationRuleID,CreatedBy,
				CreatedOn,UpdatedBy,UpdatedOn,Tooltip,MinLength,[MaxLength],SortOrder,ClientID,IsDisplay,IsRenderOnSingleRow,RequiredValidationMessage)
				select @RequestTypeTitleID RequestTypeTitleID,'Where do you perform work?' [Label],'DROPDOWN' [Type],0 IsRequired,null DefaultValue,'PerformWorkDDL' DataKey,1 IsActive,null AccessByRoles
				,null ControlValidationRuleID,@CreatedBy CreatedBy,getdate() CreatedOn,null UpdatedBy,null UpdatedOn,null Tooltip,null [MinLength],null [MaxLength]
				,7 SortOrder,@ClientID ClientID,1 IsDisplay,0 IsRenderOnSingleRow,null RequiredValidationMessage

				Insert into CaseManagementRequestTypeControl (RequestTypeTitleID,[Label],[Type],IsRequired,DefaultValue,DataKey,IsActive,AccessByRoles,ControlValidationRuleID,CreatedBy,
				CreatedOn,UpdatedBy,UpdatedOn,Tooltip,MinLength,[MaxLength],SortOrder,ClientID,IsDisplay,IsRenderOnSingleRow,RequiredValidationMessage)
				select @RequestTypeTitleID RequestTypeTitleID,'Message' [Label],'TEXT (MULTILINE)' [Type],1 IsRequired,null DefaultValue,null DataKey,1 IsActive,null AccessByRoles
				,null ControlValidationRuleID,@CreatedBy CreatedBy,getdate() CreatedOn,null UpdatedBy,null UpdatedOn,'Hi, I need help' Tooltip,null [MinLength],null [MaxLength]
				,8 SortOrder,@ClientID ClientID,1 IsDisplay,1 IsRenderOnSingleRow,'Message is required. Please enter your message.' RequiredValidationMessage
				
				FETCH NEXT FROM RequestTypeTitle_Cursor
				INTO @RequestTypeTitleID
			end
		CLOSE RequestTypeTitle_Cursor
		DEALLOCATE RequestTypeTitle_Cursor
		DROP TABLE #TblTypeTitleID

		COMMIT TRAN  
	END TRY
	BEGIN CATCH  
		ROLLBACK TRAN    
		EXEC uspErrorHandling 
	END CATCH   
END

GO

