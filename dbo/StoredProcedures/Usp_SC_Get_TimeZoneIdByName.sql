
CREATE PROCEDURE [Usp_SC_Get_TimeZoneIdByName]

-- =============================================
-- Author		: Aravindhan
-- Create date	: 07-AUG-2023
-- Description	: Get TimeZone ID by Name
-- EXEC command : EXEC Usp_SC_Get_TimeZoneIdByName 12245

-- =============================================
@StandardName INT = 0

AS
BEGIN
	BEGIN TRY
	 SET NOCOUNT ON;             
	
	  IF(@StandardName IS NOT NULL)
		BEGIN
			 SELECT TZ.Id,
                    TZ.Identifier,
                    TZ.DisplayName,
					TZ.StandardName
             FROM Timezone TZ WITH (NOLOCK)
             WHERE TZ.IsActive = 1 AND Tz.StandardName = @StandardName
	 END;		

	 SET NOCOUNT OFF;
	 END TRY
	 BEGIN CATCH
		EXEC dbo.uspErrorHandling;
	 END CATCH;
END;

GO

