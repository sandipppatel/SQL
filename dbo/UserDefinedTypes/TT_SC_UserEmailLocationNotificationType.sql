CREATE TYPE [dbo].[TT_SC_UserEmailLocationNotificationType] AS TABLE (
    [UserEmailLocationNotificationID] INT      NULL,
    [UserID]                          INT      NULL,
    [JobEmailNotificationTypeID]      INT      NULL,
    [CountryID]                       INT      NULL,
    [StateID]                         INT      NULL,
    [IsActive]                        BIT      NULL,
    [CreatedDate]                     DATETIME NULL,
    [CreatedBy]                       INT      NULL);


GO

