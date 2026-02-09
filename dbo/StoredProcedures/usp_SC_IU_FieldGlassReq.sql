
CREATE PROCEDURE[usp_SC_IU_FieldGlassReq]
-- =============================================
-- Author: HARESH KYADA
-- Create date	: 03 NOV 2022
-- Description	: Insert fieldglass job
/*Parameters	: Exec [usp_SC_IU_FieldGlassReq] 
*/
(
@Xml VARCHAR(max)-- = ''
,@CityName VARCHAR(50)=NULL
,@Zipcode VARCHAR(20)=NULL
,@ClientID INT=NULL
,@JobDescription VARCHAR(MAX)=NULL
,@JobTitle VARCHAR(100)=NULL
,@ETag VARCHAR(50)=NULL
)
AS
BEGIN
	BEGIN TRY
		IF @ClientID=0
			BEGIN
				SET @ClientID=NULL
			END

		DECLARE @ID INT=0

		IF(@ETag IS NOT NULL)--import job from Amazon S3 Bucket if Exist with ETag than update else insert
			BEGIN
				IF EXISTS(select 1 from FieldGlassMaster WITH(NOLOCK) WHERE ETag=@ETag)
					BEGIN
						UPDATE FieldGlassMaster
							SET FieldglassData=@Xml
						WHERE ETag=@ETag
					END
				ELSE
					BEGIN
						INSERT INTO FieldGlassMaster(FieldglassData,CreatedDate,CityName,Zipcode,ClientID,JobDescription,JobTitle,ETag)	
						VALUES(@Xml,GETDATE(),@CityName,@Zipcode,@ClientID,@JobDescription,@JobTitle,@ETag)
						SET @ID = IDENT_CURRENT('FieldGlassMaster')
					END
			END
		ELSE
			BEGIN
				INSERT INTO FieldGlassMaster(FieldglassData,CreatedDate,CityName,Zipcode,ClientID,JobDescription,JobTitle)	
				VALUES(@Xml,GETDATE(),@CityName,@Zipcode,@ClientID,@JobDescription,@JobTitle)
				SET @ID = IDENT_CURRENT('FieldGlassMaster')
			END
		
		
		IF @ID>0
			BEGIN
				DECLARE @Url VARCHAR(255)=NULL
				SELECT @Url=keyvalue FROM  AppConfig WITH(NOLOCK) WHERE KeyText='IndicatorBox.Fieldglass.Scoreview' AND CompanyID=1 AND ClientID IS NULL
				IF LEN(@Url)>0
					BEGIN
						SET @Url=@Url+LTRIM(RTRIM(STR(@ID)))
						UPDATE FieldGlassMaster SET ScoreUrl=@Url WHERE FieldglassID=@ID
					END
			END 

		SELECT @ID  
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

