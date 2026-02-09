


CREATE PROCEDURE [Beta_usp_IU_CityMasterByCountry]
	-- =============================================
	-- Author :Krutitur 
-- Create date	: 22/02/2023
	-- Description	: Insert or update CityMaster for individual 
	/* Parameters	: Exec [Beta_usp_IU_CityMasterByCountry] 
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
					if (NOT EXISTS (SELECT 1 FROM CityMaster WITH(NOLOCK) WHERE CityName = @CityName And CompanyID=@CompanyID and StateID = @StateID and CityID not in (@CityID)))
					begin
						INSERT INTO [dbo].CityMaster (CityName,StateID,CompanyID)
						VALUES (RTRIM(LTRIM(@CityName)),@StateID,@CompanyID)

						SET @ID = IDENT_CURRENT('CityMaster')
						end 
						else 
						begin
						set @ID = 0
						end 
					END
				ELSE
					BEGIN
					if((select COUNT(*) CityID from CityMaster where CityName = RTRIM(LTRIM(@CityName)) and StateID = @StateID and CompanyID=@CompanyID and CityID not in (@CityID))=0) 
						begin
						UPDATE [dbo].CityMaster
							SET CityName = RTRIM(LTRIM(@CityName))
								,StateID = @StateID
								,CompanyID=@CompanyID
							WHERE CityID = @CityID
					SET @ID = @CityID
					end 
					else 
					begin
					set @ID = 0
					end 
				END			
			END
	SELECT @ID
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

