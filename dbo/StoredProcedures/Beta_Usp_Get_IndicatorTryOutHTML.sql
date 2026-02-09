CREATE PROCEDURE [Beta_Usp_Get_IndicatorTryOutHTML]
-- =============================================
-- Author		:	Sandip Patel
-- Create date	:	23 Feb 2022
-- Description	:	Create the Indicator Try Out Page from TemplatMaster adn Input Values.
-- Parameters	:	EXEC [Beta_Usp_Get_IndicatorTryOutHTML] 110, 80, 54, 1
-- =============================================
-- Add the parameters for the stored procedure here
-----DECLARE
@ClientID     INT = 0,
@JAIScore     INT = 0,
@LAIScore     INT = 0,
@IsShownRightHTML bit = 1 
AS
     BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;
         BEGIN TRY
            DECLARE @StrHtml VARCHAR(max) = '', @RightStrHtml VARCHAR(max) = '', @IsFullHTML bit = 0  
			
			--IF NOT EXISTS(Select 1 from [dbo].[TenantDetailTypeTxn] TDT WITH(NOLOCK)
			--		INNER JOIN [dbo].[TenantMaster] TM WITH(NOLOCK) ON TDT.TenantMAsterid = TM.TenantMAsterid
			--	 WHERE TM.ClientID = @ClientID and TenantDetailTypeId = 18)
			--BEGIN
			 SELECT @IsFullHTML = 1;
			--END
			--ELSE 
			--BEGIN
			--	Select @IsFullHTML = CASE WHEN UPPER(LTRIM(RTRIM(TDT.Value))) = 'TRUE' THEN 1 ELSE 0 END
			--		FROM [dbo].[TenantDetailTypeTxn] TDT WITH(NOLOCK)
			--		INNER JOIN [dbo].[TenantMaster] TM WITH(NOLOCK) ON TDT.TenantMAsterid = TM.TenantMAsterid
			--	 WHERE TM.ClientID = @ClientID and TenantDetailTypeId = 18
			
			--END 


			SELECT @StrHtml = SectionContent from [dbo].[TenantSectionMaster] WITH(NOLOCK) WHERE
					  (( @IsFullHTML = 1 and 
					  TenantSectionMasterId = 6 ) 
					  OR ( @IsFullHTML = 0 and 
					  TenantSectionMasterId = 5 ) )


			--IF NOT EXISTS(Select 1 from [dbo].[TenantSectionTxn] TDT WITH(NOLOCK)
			--		INNER JOIN [dbo].[TenantMaster] TM WITH(NOLOCK) ON TDT.TenantMAsterid = TM.TenantMAsterid
			--	 where TM.ClientID = @ClientID)  
			--BEGIN
				SELECT @RightStrHtml = SectionContent from [dbo].[TenantSectionMaster] WITH(NOLOCK) WHERE
					  TenantSectionMasterId = 5
			--END
			--ELSE 
			--BEGIN
			--	SELECT TOP 1 @RightStrHtml = SectionContent from [dbo].[TenantSectionTxn] TDT WITH(NOLOCK)
			--		INNER JOIN [dbo].[TenantMaster] TM WITH(NOLOCK) ON TDT.TenantMAsterid = TM.TenantMAsterid
			--	 WHERE TM.ClientID = @ClientID ORDER BY 1 DESC

			--END

			IF @ClientID = 0 OR @ClientID is null OR NOT EXISTS (Select 1 from [IndicatorScoreBreakdown] WITH(NOLOCK) Where ClientID = @ClientID)
			BEGIN
				SET @ClientID = 110
			END

			---------------------------------- @JAIScore
			DECLARE  @JAIVideoLink varchar(250) = '', 
					  @JAITitle  varchar(150) = '', 
					  @JAIThumbnailLink varchar(250) = '',
					  @LAIVideoLink varchar(250) = '', 
					  @LAITitle  varchar(150) = '', 
					  @LAIThumbnailLink varchar(250) = ''

			SELECT @JAIVideoLink = [VideoLink]
					  ,@JAITitle = [Title]
					  ,@JAIThumbnailLink = [ThumbnailLink]
				  FROM [dbo].[IndicatorScoreBreakdown] TDT WITH (NOLOCK) 
				  INNER JOIN [dbo].[ClientMaster] TM WITH(NOLOCK) ON TDT.Clientid = TM.Clientid
				  INNER JOIN [dbo].[IndicatorTypeMaster] ITM WITH(NOLOCK) ON ITM.[IndicatorTypeID] = TDT.[IndicatorTypeID]
				  WHERE @JAIScore Between [MinScore] and [MaxScore]
				  AND IndicatorTypeText = 'JAI'
				  AND TM.ClientID = @ClientID

			---------------------------------- @LAIScore
			SELECT @LAIVideoLink = [VideoLink]
					  ,@LAITitle = [Title]
					  ,@LAIThumbnailLink = [ThumbnailLink]
				  FROM [dbo].[IndicatorScoreBreakdown] TDT WITH (NOLOCK) 
				  INNER JOIN [dbo].[ClientMaster] TM WITH(NOLOCK) ON TDT.Clientid = TM.Clientid
				  INNER JOIN [dbo].[IndicatorTypeMaster] ITM WITH(NOLOCK) ON ITM.[IndicatorTypeID] = TDT.[IndicatorTypeID]
				  WHERE @LAIScore Between [MinScore] and [MaxScore]
				  AND IndicatorTypeText = 'LAI'
				  AND TM.ClientID = @ClientID


			SET @RightStrHtml = REPLACE(REPLACE(REPLACE(REPLACE(@RightStrHtml, '#video-url-jai#',ISNULL(@JAIVideoLink,'')), 
											'#video-thumbnail-jai#', ISNULL(@JAIThumbnailLink,'')),
												'#video-title-jai#', ISNULL(@JAITitle,'')),
													'#video-text-jai#', 'What my <b>JAI</b> score means')

			SET @RightStrHtml = REPLACE(REPLACE(REPLACE(REPLACE(@RightStrHtml, '#video-url-lai#',ISNULL(@LAIVideoLink,'')), '#video-thumbnail-lai#', ISNULL(@LAIThumbnailLink,'')),'#video-title-lai#', ISNULL(@LAITitle,'')),'#video-text-lai#', 'What my <b>LAI</b> score means')

			SET @StrHtml = REPLACE(REPLACE(@StrHtml,'#JAIScore#', LTRIM(RTRIM(STR(@JAIScore))))
									,'#LAIScore#', LTRIM(RTRIM(STR(@LAIScore))))

			IF @IsShownRightHTML = 1
			BEGIN
				SET @StrHtml = @RightStrHtml
			END
			ELSE
			BEGIN
				SET @StrHtml = REPLACE(@StrHtml, '#Indicator-Try-Out#' ,@RightStrHtml)	
			END



			Select @StrHtml IndicatorHTMLPage, TenantMasterId = (Select top 1 TenantMasterId from TenantMaster WITH(NOLOCK) WHERE ClientID = @ClientID), ClientID = @ClientID 
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

