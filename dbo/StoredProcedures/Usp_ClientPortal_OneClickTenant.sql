CREATE PROCEDURE [Usp_ClientPortal_OneClickTenant]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 2023-11-23
-- Description:	One Click Portal Creation
-- =============================================
@SiteName AS NVARCHAR(128),
@FolderName AS NVARCHAR(128),
@DomainDirectory AS NVARCHAR(128),
@Host AS NVARCHAR(128),
@Description AS NVARCHAR(512),
@CompanyId AS INT,
@CommunityClientId AS INT,
@CountryId AS INT,
@PrimaryColor AS NVARCHAR(16),
@SecondaryColor AS NVARCHAR(16),
@IsActive AS BIT,
@ClientId AS INT,
@RepalceKeywordFrom AS NVARCHAR(MAX),
@RepalceKeywordTo AS NVARCHAR(MAX),
@TenantMasterId AS INT = NULL,
@CopyTenantMasterId AS INT = NULL
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		BEGIN TRANSACTION;

		IF NOT EXISTS (SELECT TOP 1
					*
				FROM TenantMaster TM WITH (NOLOCK)
				WHERE TM.SiteName = @SiteName AND TM.DomainDirectory = @DomainDirectory)
		BEGIN
			INSERT INTO [dbo].[TenantMaster] ([SiteName]
			, [FolderName]
			, [Host]
			, [Description]
			, [CompanyId]
			, [ClientId]
			, [CountryId]
			, [CommunityClientId]
			, [PrimaryColor]
			, [SecondaryColor]
			, [IsActive]
			, [IsAllRoleAccess]
			, [DomainDirectory])
				VALUES (@SiteName, @FolderName, @Host, @Description, @CompanyId, @ClientId, @CountryId, @CommunityClientId, @PrimaryColor, @SecondaryColor, @IsActive, 1, @DomainDirectory)

			SET @TenantMasterId = IDENT_CURRENT('TenantMaster');

			INSERT INTO [dbo].[TenantLayout] ([TenantMasterId]
		, [HeaderLayoutGridName]
		, [FooterLayoutGridName]
		, [HeaderContent]
		, [HeaderNavCss]
		, [HeaderNavLightCss]
		, [HeaderNavDarkCss]
		, [FooterContent]
		, [FooterCss]
		, [FooterLightCss]
		, [FooterDarkCss]
		, [CreatedBy]
		, [CreatedDate])

			SELECT TOP 1
				@TenantMasterId
			   ,[HeaderLayoutGridName]
			   ,[FooterLayoutGridName]
			   ,[HeaderContent]
			   ,[HeaderNavCss]
			   ,[HeaderNavLightCss]
			   ,[HeaderNavDarkCss]
			   ,[FooterContent]
			   ,[FooterCss]
			   ,[FooterLightCss]
			   ,[FooterDarkCss]
			   ,[CreatedBy]
			   ,GETDATE()
			FROM TenantLayout WITH (NOLOCK)
			WHERE TenantMasterId = @CopyTenantMasterId;

		INSERT INTO [dbo].[TenantSiteSetting] ([TenantMasterId]
		, [EnablePasscode]
		, [PasscodeText]
		, [IsCaseSensitive]
		, [RequestEmailsForPasscode]
		, [EnableInstructionPanel]
		, [InstructionPanelText]
		, [JoinTheMovement])
			SELECT TOP 1
				@TenantMasterId
			   ,[EnablePasscode]
			   ,[PasscodeText]
			   ,[IsCaseSensitive]
			   ,[RequestEmailsForPasscode]
			   ,[EnableInstructionPanel]
			   ,[InstructionPanelText]
			   ,[JoinTheMovement]
			FROM TenantSiteSetting WITH (NOLOCK)
			WHERE TenantMasterId = @CopyTenantMasterId;

		INSERT INTO [dbo].[TenantDetailTypeTxn] ([TenantMasterId]
		, [TenantDetailTypeId]
		, [value]
		, [ChildValue])
			SELECT
				@TenantMasterId
			   ,[TenantDetailTypeId]
			   ,[value]
			   ,[ChildValue]
			FROM TenantDetailTypeTxn WITH (NOLOCK)
			WHERE TenantMasterId = @CopyTenantMasterId;

		INSERT INTO [dbo].[TenantMasterMenuTxn] ([ClientMenuId]
		, [TenantMasterId]
		, [CustomMenuName]
		, [ForEmployee]
		, [ForGuest]
		, [RenderEmployeeMenu]
		, [RenderGuestMenu]
		, [TenantHeaderId])
			SELECT
				[ClientMenuId]
			   ,@TenantMasterId
			   ,[CustomMenuName]
			   ,[ForEmployee]
			   ,[ForGuest]
			   ,[RenderEmployeeMenu]
			   ,[RenderGuestMenu]
			   ,[TenantHeaderId]
			FROM TenantMasterMenuTxn WITH (NOLOCK)
			WHERE TenantMasterId = @CopyTenantMasterId;

		INSERT INTO [dbo].[TenantSectionTxn] ([TenantMasterId]
		, [ClientMenuId]
		, [TenantDataSectionMasterId]
		, [SectionName]
		, [SectionContent]
		, [InternalStyle]
		, [InternalScript]
		, [ExternalStyle]
		, [ExternalScript]
		, [IsDynamicDataLoad]
		, [SortIndex])

			SELECT
				@TenantMasterId
			   ,[ClientMenuId]
			   ,[TenantDataSectionMasterId]
			   ,[SectionName]
			   ,REPLACE([SectionContent], @RepalceKeywordFrom, @RepalceKeywordTo) AS [SectionContent]
			   ,[InternalStyle]
			   ,[InternalScript]
			   ,[ExternalStyle]
			   ,[ExternalScript]
			   ,[IsDynamicDataLoad]
			   ,[SortIndex]
			FROM TenantSectionTxn WITH (NOLOCK)
			WHERE TenantMasterId = @CopyTenantMasterId;

		INSERT INTO [dbo].[TenantTemplateLayoutTxn] ([TenantMasterId]
		, [Title]
		, [Layout]
		, [IsActive])
			SELECT
				@TenantMasterId
			   ,[Title]
			   ,REPLACE([Layout], @RepalceKeywordFrom, @RepalceKeywordTo) AS [Layout]
			   ,[IsActive]
			FROM TenantTemplateLayoutTxn WITH (NOLOCK)
			WHERE TenantMasterId = @CopyTenantMasterId;

		INSERT INTO [dbo].[TenantTemplateTxn] ([TenantTemplateTypeId]
		, [TenantMasterId]
		, [Title]
		, [Subject]
		, [Body]
		, [HashTags]
		, [IsActive]
		, [TenantTemplateLayoutTxnId])

			SELECT
				[TenantTemplateTypeId]
			   ,@TenantMasterId
			   ,[Title]
			   ,REPLACE([Subject], @RepalceKeywordFrom, @RepalceKeywordTo) AS [Subject]
			   ,REPLACE([Body], @RepalceKeywordFrom, @RepalceKeywordTo) AS [Body]
			   ,[HashTags]
			   ,[IsActive]
			   ,[TenantTemplateLayoutTxnId]
			FROM TenantTemplateTxn WITH (NOLOCK)
			WHERE TenantMasterId = @CopyTenantMasterId;

		INSERT INTO [dbo].[TenantThemeDataTxn] ([TenantMasterId]
		, [KeyName]
		, [value]
		, [IsCustom])
			SELECT
				@TenantMasterId
			   ,[KeyName]
			   ,[value]
			   ,[IsCustom]
			FROM TenantThemeDataTxn WITH (NOLOCK)
			WHERE TenantMasterId = @CopyTenantMasterId;

		INSERT INTO [dbo].[TenantSeoManager] ([TenantMasterId]
		, [ClientMenuId]
		, [RenderMetaTag]
		, [MetaDescription]
		, [MetaKeywords]
		, [MetaCanonical]
		, [MetaImagePath]
		, [CreatedAt]
		, [CreatedBy])
			SELECT
				@TenantMasterId
			   ,[ClientMenuId]
			   ,[RenderMetaTag]
			   ,REPLACE([MetaDescription], @RepalceKeywordFrom, @RepalceKeywordTo) AS [MetaDescription]
			   ,REPLACE([MetaKeywords], @RepalceKeywordFrom, @RepalceKeywordTo) AS [MetaKeywords]
			   ,REPLACE([MetaCanonical], @RepalceKeywordFrom, @RepalceKeywordTo) AS [MetaCanonical]
			   ,REPLACE([MetaImagePath], @RepalceKeywordFrom, @RepalceKeywordTo) AS [MetaImagePath]
			   ,GETDATE()
			   ,[CreatedBy]
			FROM TenantSeoManager WITH (NOLOCK)
			WHERE TenantMasterId = @CopyTenantMasterId;

		INSERT INTO [dbo].[TenantFooter] ([TenantMasterId]
		, [Footer]
		, [CreatedDate]
		, [CreatedBy])
			SELECT
				@TenantMasterId
			   ,[Footer]
			   ,GETDATE()
			   ,[CreatedBy]
			FROM TenantFooter WITH (NOLOCK)
			WHERE TenantMasterId = @CopyTenantMasterId;

		INSERT INTO [dbo].[TenantHeader] ([TenantMasterId]
		, [Title]
		, [Header]
		, [CreatedDate]
		, [CreatedBy])
			SELECT
				@TenantMasterId
			   ,[Title]
			   ,[Header]
			   ,GETDATE()
			   ,[CreatedBy]
			FROM TenantHeader WITH (NOLOCK)
			WHERE TenantMasterId = @CopyTenantMasterId;

		COMMIT TRANSACTION;

		SELECT
			@TenantMasterId;
		END;
		 ELSE
		 BEGIN
		 SELECT 0;
		 END;
		
	END TRY
	BEGIN CATCH
		IF @@trancount > 0
			ROLLBACK TRANSACTION;
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

