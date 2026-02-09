CREATE TABLE [dbo].[VerificationCode] (
    [VerificationCodeId] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]             INT              NOT NULL,
    [Code]               NVARCHAR (10)    NOT NULL,
    [DateGeneratedUtc]   DATETIME         NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_VerificationCodeId] PRIMARY KEY CLUSTERED ([VerificationCodeId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

