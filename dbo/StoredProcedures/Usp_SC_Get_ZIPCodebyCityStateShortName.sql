
CREATE PROCEDURE [Usp_SC_Get_ZIPCodebyCityStateShortName]
-- =============================================
-- Author: Brett Wertz
-- Create date	: Apr 14, 2021
-- Description	: ZIPCode by City and State
-- Parameters	: Exec Usp_SC_Get_ZIPCodebyCityStateShortName @City='Lynchburg', @State='VA'
-- Parameters	: Exec Usp_SC_Get_ZIPCodebyCityStateShortName @City='Devens', @State='MA' -- Should return ZC 01434
-- Parameters	: Exec Usp_SC_Get_ZIPCodebyCityStateShortName @City='La Grange', @State='GA' -- Should return ZC 30261
-- Parameters	: Exec Usp_SC_Get_ZIPCodebyCityStateShortName @City='Somerset', @State='NJ' -- Should return ZC 08875
-- =============================================
@City		VARCHAR(100) = NULL,
@State		VARCHAR(100) = NULL, 
@StateName	VARCHAR(100) = NULL
AS
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;
		DECLARE @Rows INT = 0;
		SET @ROWS = 
		(
			SELECT COUNT(1)
			FROM ZIPCodeMaster AS ZM WITH (NOLOCK)
			INNER JOIN CityMaster AS CM WITH (NOLOCK) ON ZM.CityID = CM.CityID
			INNER JOIN StateMaster AS SM WITH (NOLOCK) ON CM.StateID = SM.StateID
			WHERE CM.CityName LIKE '%' + @City + '%'
					AND ((@State IS NOT NULL AND @State <> '' AND SM.StateShortName LIKE '%' + @State + '%')
						OR (@StateName IS NOT NULL AND @StateName <> '' AND SM.StateName LIKE '%' + @StateName + '%'))
		);

		IF @Rows = 0
			BEGIN
				-- Some cities, like LaGrange GA, are in the DB as 'La Grange' and 'LaGrange'
				SET @City = REPLACE(@City, ' ', '%');
				SELECT TOP (1) ZM.CityID,
					CM.CityName,
					SM.StateID, 
					SM.StateShortName, 
					SM.StateName,
					ZM.ZIPCodeID,
					ZM.ZIPCode
				FROM ZIPCodeMaster AS ZM WITH (NOLOCK)
				INNER JOIN CityMaster AS CM WITH (NOLOCK) ON ZM.CityID = CM.CityID
				INNER JOIN StateMaster AS SM WITH (NOLOCK) ON CM.StateID = SM.StateID
				WHERE CM.CityName LIKE '%' + @City + '%'
					AND ((@State IS NOT NULL AND @State <> '' AND SM.StateShortName LIKE '%' + @State + '%')
						OR (@StateName IS NOT NULL AND @StateName <> '' AND SM.StateName LIKE '%' + @StateName + '%'));
			END
		ELSE 
			BEGIN
				SELECT TOP (1) ZM.CityID,
					CM.CityName,
					SM.StateID, 
					SM.StateShortName, 
					SM.StateName,
					ZM.ZIPCodeID,
					ZM.ZIPCode
				FROM ZIPCodeMaster AS ZM WITH (NOLOCK)
				INNER JOIN CityMaster AS CM WITH (NOLOCK) ON ZM.CityID = CM.CityID
				INNER JOIN StateMaster AS SM WITH (NOLOCK) ON CM.StateID = SM.StateID
				WHERE CM.CityName LIKE '%' + @City + '%'
					AND ((@State IS NOT NULL AND @State <> '' AND SM.StateShortName LIKE '%' + @State + '%')
						OR (@StateName IS NOT NULL AND @StateName <> '' AND SM.StateName LIKE '%' + @StateName + '%'));
			END
    END TRY
    BEGIN CATCH
        EXEC dbo.Usperrorhandling;
    END CATCH;
END;

GO

