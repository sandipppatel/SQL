CREATE TABLE [dbo].[UserRegistrationVerification] (
    [UserRegistrationVerificationID] INT              IDENTITY (1, 1) NOT NULL,
    [Email]                          VARCHAR (150)    NOT NULL,
    [UserID]                         INT              NULL,
    [ClientID]                       INT              NULL,
    [CompanyID]                      INT              NULL,
    [CompanyName]                    VARCHAR (500)    NULL,
    [VerificationCode]               VARCHAR (500)    NULL,
    [ExpiryDatetime]                 DATETIME         CONSTRAINT [DF_UserRegistrationVerification_ExpiryDatetime] DEFAULT (dateadd(hour,(48),getdate())) NOT NULL,
    [VerificationDatetime]           DATETIME         NULL,
    [IsVerify]                       BIT              CONSTRAINT [DF_UserRegistrationVerification_IsVerify] DEFAULT ((0)) NOT NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserRegistrationVerification] PRIMARY KEY CLUSTERED ([UserRegistrationVerificationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

