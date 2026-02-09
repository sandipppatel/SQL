

CREATE PROCEDURE [Beta_usp_IU_CityMaster]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 09/12/2017
	-- Description	: Insert or update CityMaster for individual 
	/* Parameters	: Exec [Usp_IU_CityMaster] 
						@CityID=1
						,@CityName=N'Abbeville'
						,@StateID=3
	*/
	-- =============================================
	@CityID INT=0
	,@CityName VARCHAR(100)=null
	,@StateID INT=0
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
		IF (@CityName<>'' 
			AND @CityName IS NOT NULL 
			AND @StateID<>0
			AND EXISTS (SELECT 1 FROM StateMaster WITH(NOLOCK) WHERE StateID = @StateID And CompanyID=@CompanyID))
			BEGIN		
				IF (@CityID=0 OR NOT EXISTS (SELECT 1 FROM CityMaster WITH(NOLOCK) WHERE CityID = @CityID And CompanyID=@CompanyID))
					BEGIN
						INSERT INTO [dbo].CityMaster (CityName,StateID,CompanyID)
						VALUES (RTRIM(LTRIM(@CityName)),@StateID,@CompanyID)

						SET @ID = IDENT_CURRENT('CityMaster')
					END
				ELSE
					BEGIN
						UPDATE [dbo].CityMaster
							SET CityName = RTRIM(LTRIM(@CityName))
								,StateID = @StateID
								,CompanyID=@CompanyID
							WHERE CityID = @CityID
					SET @ID = @CityID
				END			
			END
	SELECT @ID
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

