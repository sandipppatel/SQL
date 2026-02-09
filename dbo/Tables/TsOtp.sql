CREATE TABLE [dbo].[TsOtp] (
    [TsOtpID]       INT              IDENTITY (1, 1) NOT NULL,
    [Email]         NVARCHAR (255)   NOT NULL,
    [Otp]           NVARCHAR (6)     NOT NULL,
    [DateGenerated] DATETIME         NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TsOtp] PRIMARY KEY CLUSTERED ([TsOtpID] ASC) WITH (FILLFACTOR = 90)
);


GO

