/*
-- =============================================
	--Author		: Prem
	--Created On	: 6/09/2025
	-- Description	: Get Users list which are marked to sync
	--Parameters	: EXEC [USP_SC_GetUserMaster_PA]
	-- =============================================
*/
CREATE PROCEDURE [dbo].[USP_SC_GetUserMaster_PA]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        UT.UserID,
        UserEmail,
        UT.AzureUserID
    FROM 
        UserMaster UM WITH (NOLOCK)
        INNER JOIN [dbo].[UserEmailSyncTxn] UT WITH (NOLOCK) 
            ON UM.UserID = UT.UserID
    WHERE 
        UT.AzureUserID IS NOT NULL 
        AND ISNULL(UT.IsEmailSync, 0) = 1 
        AND ISNULL(IsActive, 0) = 1 
        AND UM.UserID = UT.UserID;


END;

GO

