-- =============================================
-- Author:		Suchit Khunt
-- Create date: 07-10-2021
-- Description:	Add New Tenant with Root Data
-- =============================================
CREATE PROCEDURE[Usp_SC_I_TenantMaster_Data]
@TenantMasterId AS INT = 0,
@SiteName AS NVARCHAR(128) = '',
@FolderName AS NVARCHAR(128) = '',
@Host AS NVARCHAR(128) = '',
@Description AS NVARCHAR(512) = '',
@CompanyId AS INT = 0,
@ClientId AS INT = 0,
@CountryId AS INT = 0,
@CommunityClientId AS INT = 0,
@PrimaryColor AS NVARCHAR(16) = '',
@SecondaryColor AS NVARCHAR(16) = '',
@IsActive AS BIT = 1,
@TenantMasterIdForDetailTypeTxn AS INT = 0,
@TenantMasterIdForMasterMenuTxn AS INT = 0,
@TenantMasterIdForSectionTxn AS INT = 0,
@TenantMasterIdForTemplateTxn AS INT = 0,
@TenantMasterIdForThemeDataTxn AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;
			INSERT INTO [dbo].[TenantMaster]
			   ([SiteName]
			   ,[FolderName]
			   ,[Host]
			   ,[Description]
			   ,[CompanyId]
			   ,[ClientId]
			   ,[CountryId]
			   ,[CommunityClientId]
			   ,[PrimaryColor]
			   ,[SecondaryColor]
			   ,[IsActive])
			VALUES
			   (@SiteName
			   ,@FolderName
			   ,@Host
			   ,@Description
			   ,@CompanyId
			   ,@ClientId
			   ,@CountryId
			   ,@CommunityClientId
			   ,@PrimaryColor
			   ,@SecondaryColor
			   ,@IsActive)

			SET @TenantMasterId = IDENT_CURRENT('TenantMaster');
		COMMIT TRANSACTION;


		BEGIN TRANSACTION;
			IF(@TenantMasterIdForDetailTypeTxn > 0)
			BEGIN
				INSERT INTO TenantDetailTypeTxn (TenantMasterId, TenantDetailTypeId, Value, ChildValue)
				SELECT @TenantMasterId
				  ,[TenantDetailTypeId]
				  ,[Value]
				  ,[ChildValue] FROM TenantDetailTypeTxn 
				WHERE TenantMasterId = @TenantMasterIdForDetailTypeTxn
			END;

			IF(@TenantMasterIdForMasterMenuTxn > 0)
			BEGIN
				INSERT INTO TenantMasterMenuTxn (ClientMenuId,TenantMasterId,CustomMenuName,ForEmployee,ForGuest,RenderEmployeeMenu,RenderGuestMenu)
				SELECT [ClientMenuId]
					,@TenantMasterId
					,[CustomMenuName] 
					,[ForEmployee]
					,[ForGuest]
					,[RenderEmployeeMenu]
					,[RenderGuestMenu]
					FROM TenantMasterMenuTxn
				WHERE TenantMasterId = @TenantMasterIdForMasterMenuTxn
			END;

			IF(@TenantMasterIdForSectionTxn > 0)
			BEGIN
				INSERT INTO TenantSectionTxn (TenantMasterId
,ClientMenuId
,TenantDataSectionMasterId
,SectionName
,SectionContent
,InternalStyle
,InternalScript
,ExternalStyle
,ExternalScript
,IsDynamicDataLoad
,SortIndex
,CreatedBy
,CreatedDate)
				SELECT @TenantMasterId
					,[ClientMenuId]
					,[TenantDataSectionMasterId]
					,[SectionName]
					,[SectionContent]
					,[InternalStyle]
					,[InternalScript]
					,[ExternalStyle]
					,[ExternalScript]
					,[IsDynamicDataLoad]
					,[SortIndex]
					,1
					,GETDATE() FROM TenantSectionTxn
				WHERE TenantMasterId = @TenantMasterIdForSectionTxn
			END;

			IF(@TenantMasterIdForTemplateTxn > 0)
			BEGIN
				INSERT INTO TenantTemplateTxn (TenantTemplateTypeId
,TenantMasterId
,Title
,Subject
,Body
,HashTags
,IsActive
,CreatedBy
,CreatedDate
,ForInternalUser)
				SELECT [TenantTemplateTypeId]
				      ,@TenantMasterId
				      ,[Title]
				      ,[Subject]
				      ,[Body]
				      ,[HashTags]
				      ,[IsActive]
					  ,1
					  ,GETDATE()
					  ,[ForInternalUser] FROM TenantTemplateTxn
				WHERE TenantMasterId = @TenantMasterIdForTemplateTxn
			END;

			IF(@TenantMasterIdForThemeDataTxn > 0)
			BEGIN
				INSERT INTO TenantThemeDataTxn(TenantMasterId
,KeyName
,Value
,IsCustom)
				SELECT @TenantMasterId
					,[KeyName]
					,[Value]
					,[IsCustom] FROM TenantThemeDataTxn
				WHERE TenantMasterId = @TenantMasterIdForThemeDataTxn
			END; 
		COMMIT TRANSACTION;

	SELECT @TenantMasterId;

	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

