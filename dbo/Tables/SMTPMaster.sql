CREATE TABLE [dbo].[SMTPMaster] (
    [SMTPID]        INT              IDENTITY (1, 1) NOT NULL,
    [ServerName]    VARCHAR (50)     NOT NULL,
    [PortNumber]    INT              NOT NULL,
    [IsSSLRequired] BIT              NOT NULL,
    [CreatedBy]     INT              NOT NULL,
    [CreatedDate]   DATETIME         NOT NULL,
    [ModifiedBy]    INT              NULL,
    [ModifiedDate]  DATETIME         NULL,
    [IsActive]      BIT              CONSTRAINT [DF_SMTPMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SMTPMaster] PRIMARY KEY CLUSTERED ([SMTPID] ASC) WITH (FILLFACTOR = 90)
);


GO

