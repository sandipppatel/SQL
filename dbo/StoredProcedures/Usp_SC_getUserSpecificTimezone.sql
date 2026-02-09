
CREATE PROCEDURE[Usp_SC_getUserSpecificTimezone]
-- =============================================
-- Author		:vishakha thorave
-- Create date	:03/10/2022
-- Description	:Insert Multiple Member for Scource Connect Manage your Team Page
--Exec Usp_SC_getUserSpecificTimezone 9169
-- =============================================
@UserID INT= 0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY

		select tz.Identifier from localsettings ls
            inner join Timezone tz on ls.TimeZone =tz.Id
            where ls.UserID = @UserID

         END TRY
         BEGIN CATCH
             SELECT 0;
             IF @@TRANCOUNT > 0
                 ROLLBACK TRANSACTION;
             EXEC uspErrorHandling;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

