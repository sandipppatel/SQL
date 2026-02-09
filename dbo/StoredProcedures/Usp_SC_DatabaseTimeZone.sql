


CREATE PROCEDURE  [Usp_SC_DatabaseTimeZone]
/*--------------------------------------------------------------
Author		: vishakha Thorave
Created On	: 14 desc 2023
Description	: Get Database TimeZone
Parameters	: exec Usp_SC_DatabaseTimeZone 
---------------------------------------------------------------------*/
AS
BEGIN
	BEGIN TRY
      DECLARE @TimeZone VARCHAR(50)
      EXEC MASTER.dbo.xp_regread 'HKEY_LOCAL_MACHINE',
      'SYSTEM\CurrentControlSet\Control\TimeZoneInformation',
      'TimeZoneKeyName',@TimeZone OUT
      SELECT @TimeZone

	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

