
CREATE PROCEDURE [dbo].[Usp_SC_GetAll_CityStateorZipCode_WIP]
-- =============================================
-- Author		: Deepali
-- Create date	: 15/10/2025
-- Description	: Get All Record of dbo.CityMaster or StateMaster or ZIPCodeMaster
--Parameters	: Exec [Usp_SC_GetAll_CityStateorZipCode] 'tex', '1' 
-- =============================================
@Search VARCHAR(100) = NULL,
@CountryIds VARCHAR(2000) = NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT TOP 50
			CONCAT('c-', CAST(CM.CityID AS VARCHAR(20))) AS ID
		   ,CONCAT(CM.CityName, ', ', SM.StateShortName) AS Name
		FROM CityMaster CM WITH (NOLOCK)
		INNER JOIN StateMaster SM WITH (NOLOCK)
			ON SM.StateID = CM.StateID
		INNER JOIN CountryMaster c WITH (NOLOCK)
			ON SM.CountryID = c.CountryID
		WHERE CONCAT(CM.CityName, ', ', SM.StateShortName) LIKE @Search + '%'
		AND c.CountryID IN (SELECT
				Data
			FROM [dbo].[Udf_SC_Split](@CountryIds, ','))
		UNION ALL
		SELECT TOP 50
			CONCAT('s-', CAST(sm.StateID AS VARCHAR(20))) AS ID
		   ,CONCAT(sm.StateName, ' ', '(', sm.StateShortName, ')') AS Name
		FROM StateMaster sm WITH (NOLOCK)
		INNER JOIN CountryMaster c WITH (NOLOCK)
			ON sm.CountryID = c.CountryID
		WHERE StateName LIKE @Search + '%'
		AND c.CountryID IN (SELECT
				Data
			FROM [dbo].[Udf_SC_Split](@CountryIds, ','))
		UNION ALL
		SELECT TOP 50  
			CONCAT('z-', CAST(ZCM.ZIPCodeID AS VARCHAR(20))) AS ID
			,CONCAT(CM.CityName, ', ', SM.StateShortName, ' ',  ZCM.ZIPCode) AS Name	 
		FROM ZIPCodeMaster ZCM WITH (NOLOCK)
		INNER JOIN CityMaster CM WITH (NOLOCK)
			ON CM.CityID = ZCM.CityID
		INNER JOIN StateMaster SM WITH (NOLOCK)
			ON SM.StateID = CM.StateID
		INNER JOIN CountryMaster c WITH (NOLOCK)
			ON SM.CountryID = c.CountryID
		WHERE ZCM.ZIPCode LIKE @Search + '%'
		AND c.CountryID IN (SELECT
				Data
			FROM [dbo].[Udf_SC_Split](@CountryIds, ','));
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling;
	END CATCH;
END;

GO

