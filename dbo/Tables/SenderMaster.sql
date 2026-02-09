CREATE TABLE [dbo].[SenderMaster] (
    [SenderID]      INT              IDENTITY (1, 1) NOT NULL,
    [SMTPID]        INT              NOT NULL,
    [SenderName]    VARCHAR (100)    NOT NULL,
    [SenderEmail]   VARCHAR (255)    NOT NULL,
    [Password]      VARCHAR (200)    NOT NULL,
    [CreatedBy]     INT              NOT NULL,
    [CreatedDate]   DATETIME         NOT NULL,
    [ModifiedBy]    INT              NULL,
    [ModifiedDate]  DATETIME         NULL,
    [IsActive]      BIT              NOT NULL,
    [IsConfirmed]   BIT              NOT NULL,
    [ConfirmedDate] DATETIME         NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    [PWDText]       VARCHAR (250)    NULL,
    CONSTRAINT [PK_SenderMaster] PRIMARY KEY CLUSTERED ([SenderID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SenderMaster_SMTPMaster] FOREIGN KEY ([SMTPID]) REFERENCES [dbo].[SMTPMaster] ([SMTPID])
);


GO

