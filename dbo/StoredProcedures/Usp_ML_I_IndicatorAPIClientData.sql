CREATE PROCEDURE [Usp_ML_I_IndicatorAPIClientData]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 11-22-2021
-- Description	: Insert or update IndicatorAPIClientData 
/*
	Parameters	: Exec [Usp_ML_I_IndicatorAPIClientData] 110,'This is a job description','Data Scientist',10010,'',69,85
*/
-- =============================================
@ClientID	int					= 0,
@JobDescriprion	varchar(max)	= NULL,
@JobTitle	varchar(150)		= NULL,
@Zipcode	varchar(50)		= NULL,
@City	varchar(50)			= NULL,
@JAI DECIMAL(5,2)				= NULL,
@LAI DECIMAL(5,2)				= NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT, @KeyEnscrypt varchar(500) = ''

		 

			INSERT INTO [dbo].IndicatorAPIClientData (ClientID	,
						JobDescriprion	,
						JobTitle	,
						Zipcode	,
						City	,
						JAI,
						LAI)
				VALUES (@ClientID	,
						@JobDescriprion	,
						@JobTitle	,
						@Zipcode	,
						@City	,
						@JAI	,
						@LAI)

				SET @ID = IDENT_CURRENT('IndicatorAPIClientData')
			 

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

