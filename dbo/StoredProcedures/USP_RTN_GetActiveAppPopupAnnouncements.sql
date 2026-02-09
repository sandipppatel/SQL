

CREATE PROCEDURE [USP_RTN_GetActiveAppPopupAnnouncements] 
-- =============================================
-- Author:		<Chirag Mankani>
-- Create date: <08 Aug 2024>
-- Description:	This procedure will fetch announcements based on the IsActive status and the DisplayForAllUser flag.
-- =============================================

@PlateformID INT = 0
AS
BEGIN TRY
    BEGIN TRANSACTION;
    BEGIN
        SELECT TOP 1 
            PopupAnnouncementID,
            Title,
            IsDissmissable,
            Message,
            DisplayForAllUser,
            IsActive,
            PlateformID
        FROM 
            PopupAnnouncement
        WHERE 
            IsActive = 1
            AND (PlateformID = 0 OR PlateformID = @PlateformID)
        ORDER BY 
            PopupAnnouncementID DESC;
    END;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    SELECT 'Error Message' [Message];
    EXEC uspErrorHandling;
END CATCH;

GO

