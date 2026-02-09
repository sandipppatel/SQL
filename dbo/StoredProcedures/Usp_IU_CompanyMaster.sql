CREATE PROCEDURE [Usp_IU_CompanyMaster]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 19-01-2016
	-- Description	: Insert or update CompanyMaster for individual 
	/*
		Parameters	: Exec [Usp_IU_CompanyMaster]			
					  @CompanyID =1
					  ,@CompanyCode=N'RCI00001'
					  ,@CompanyName=N'Rangam Consultants Inc.' 
					  ,@IsActive=1
					  ,@CompanyBusinessTypeTxns=N'3'
					  ,@CompanyWebsiteText =N'www.rangam.COM'
					  ,@CompanyMarketingSignatureText  = N'
		<span style="FONT-SIZE: 10pt; COLOR: black; FONT-FAMILY: Arial">
				<strong> </strong>
				<p class="MsoNormal" style="MARGIN: 0in 0in 0pt; LINE-HEIGHT: 12pt; mso-layout-grid-align: none">
						<strong>
								<span style="FONT-SIZE: 10pt; COLOR: black; FONT-FAMILY: Arial">#UserName#</span>
						</strong>
						<span style="FONT-SIZE: 10pt; COLOR: black; FONT-FAMILY: Arial">
								<?xml:namespace prefix = o ns = "urn:schemas-microsoft-com:office:office" /?>
								<o:p>
								</o:p>
						</span>
				</p>
				<p class="MsoNormal" style="MARGIN: 0in 0in 0pt; LINE-HEIGHT: 12pt; mso-layout-grid-align: none">
						<span style="FONT-SIZE: 10pt; COLOR: black; FONT-FAMILY: Arial">#CompanyAddress#</span>
				</p>
				<span style="FONT-SIZE: 10pt; COLOR: black; FONT-FAMILY: Arial">
						<p class="MsoNormal" style="MARGIN: 0in 0in 0pt; mso-layout-grid-align: none">
								<span style="FONT-SIZE: 10pt; COLOR: black; FONT-FAMILY: Arial">Direct No:- #DirectPhoneNo# x #Ext#<br /></span>
						</p>
						<p class="MsoNormal" style="MARGIN: 0in 0in 0pt; LINE-HEIGHT: 12pt; mso-layout-grid-align: none">
								<span style="FONT-SIZE: 10pt; COLOR: black; FONT-FAMILY: Arial">
										<span style="FONT-SIZE: 10pt; COLOR: black; FONT-FAMILY: Arial">Alt No: #MainPhoneNo#<br /></span>
								</span>
								<span>Fax: #Fax# </span>
								<br />
						</p>
				</span>
				<span style="FONT-SIZE: 10pt; COLOR: black; FONT-FAMILY: Arial">
				</span>
				<p class="MsoNormal" style="MARGIN: 0in 0in 0pt; LINE-HEIGHT: 12pt; mso-layout-grid-align: none">
				</p>
				<span style="COLOR: blue">
						<font size="3">
								<p class="MsoNormal" style="MARGIN: 0in 0in 0pt; mso-layout-grid-align: none">
										<span style="FONT-SIZE: 10pt; COLOR: black; FONT-FAMILY: Arial">Email: #DefaultEmail#<br /><font color="#0000ff"><u>#CompanyWebSite#</u></font></span>
										<br />
								</p>
						</font>
				</span>
		</span>
		<span style="COLOR: blue">
				<font size="3">
						<font face="Tms Rmn" color="#ff0000" size="1">
								<font size="2">FOR ALL CURRENT OPEN JOBS @ RANGAM </font>
						</font>
						<u>
								<font face="Tms Rmn" color="#0000ff" size="1">
										<font size="2">
												<a href="http://www.rangam.com/Adm_Preview.aspx?RequestFor=PAGE&amp;RequestedId=8">CLICK HERE</a>
										</font>
								</font>
						</u>
				</font>
		</span>
		'	
					  ,@CompanyLogoImage  = NULL
					  ,@CompanyLogoName  = NULL
	*/ 
	-- =============================================
	@CompanyID INT=0
	,@CompanyCode VARCHAR(20) = NULL
	,@CompanyName VARCHAR(100)= NULL
	,@IsActive BIT = 0
	,@CompanyBusinessTypeTxns VARCHAR(MAX) = NULL
	,@CompanyWebsiteText VARCHAR(255) = NULL
	,@CompanyMarketingSignatureText VARCHAR(MAX) = NULL
	,@CompanyLogoImage VARBINARY(MAX) = NULL
	,@CompanyLogoName VARCHAR(300) = NULL

AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF(@CompanyName IS NOT NULL AND @CompanyName<>'')
		BEGIN
			IF (@CompanyID=0 
				OR NOT EXISTS (SELECT 1 FROM CompanyMaster WITH (NOLOCK) WHERE CompanyID = @CompanyID))				
			BEGIN
				INSERT INTO [dbo].CompanyMaster (
				CompanyCode
				,CompanyName
				,IsActive
				)
			VALUES (
				 RTRIM(LTRIM(@CompanyCode))
				,RTRIM(LTRIM(@CompanyName))
				,@IsActive
				)

				SET @ID = IDENT_CURRENT('CompanyMaster')
				SET @CompanyID = @ID
			END
			ELSE
			BEGIN
				UPDATE [dbo].CompanyMaster
				SET CompanyCode = RTRIM(LTRIM(@CompanyCode))
					,CompanyName =RTRIM(LTRIM( @CompanyName))
					,IsActive = @IsActive
				WHERE CompanyID = @CompanyID
				SET @ID = @CompanyID
			END

			--INSERT/UPDATE FOR TXNS TABLES
			IF(@CompanyID<>0)
			BEGIN
				EXEC [usp_Company_BusinessType]  @CompanyID,@CompanyBusinessTypeTxns
				
				IF(@CompanyWebsiteText<>'' AND @CompanyWebsiteText IS NOT NULL)
				BEGIN
					IF NOT EXISTS (SELECT 1 FROM CompanyWebsite WITH (NOLOCK) WHERE CompanyID = @CompanyID)				
					BEGIN
						INSERT INTO [dbo].CompanyWebsite (						
							 CompanyWebsiteText
							 ,CompanyID
							)
						VALUES (
							 RTRIM(LTRIM(@CompanyWebsiteText))
							,@CompanyID
							)
					END
					ELSE
					BEGIN
						UPDATE [dbo].CompanyWebsite
						SET CompanyWebsiteText = RTRIM(LTRIM(@CompanyWebsiteText))
						WHERE CompanyID = @CompanyID
					END
				END

				IF(@CompanyMarketingSignatureText<>'' AND @CompanyMarketingSignatureText IS NOT NULL)
				BEGIN
					IF NOT EXISTS (SELECT 1 FROM CompanyMarketingSignature WITH (NOLOCK) WHERE CompanyID = @CompanyID)				
					BEGIN
						INSERT INTO [dbo].CompanyMarketingSignature(						
							 CompanyMarketingSignatureText
							 ,CompanyID
							)
						VALUES (
							 RTRIM(LTRIM(@CompanyMarketingSignatureText))
							,@CompanyID
							)
					END
					ELSE
					BEGIN
						UPDATE [dbo].CompanyMarketingSignature
						SET CompanyMarketingSignatureText = RTRIM(LTRIM(@CompanyMarketingSignatureText))
						WHERE CompanyID = @CompanyID
					END
				END


				IF(@CompanyLogoImage<>'' AND @CompanyLogoImage IS NOT NULL
					AND @CompanyLogoName<>'' AND @CompanyLogoName IS NOT NULL)
				BEGIN
					IF NOT EXISTS (SELECT 1 FROM CompanyLogo WITH (NOLOCK) WHERE CompanyID = @CompanyID)				
					BEGIN
						INSERT INTO [dbo].CompanyLogo(						
							  CompanyLogoImage
							 ,CompanyLogoName
							 ,CompanyID
							)
						VALUES (
							  @CompanyLogoImage
							 ,RTRIM(LTRIM(@CompanyLogoName))
							,@CompanyID
							)
					END
					ELSE
					BEGIN
						UPDATE [dbo].CompanyLogo
						SET CompanyLogoImage = @CompanyLogoImage
							,CompanyLogoName=RTRIM(LTRIM(@CompanyLogoName))
						WHERE CompanyID = @CompanyID
				END
				END
			END
			END

		

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

