CREATE TABLE [dbo].[CandHardBounseApr2023] (
    [ID]        INT              IDENTITY (1, 1) NOT NULL,
    [Email]     VARCHAR (250)    NOT NULL,
    [EmailType] CHAR (1)         NULL,
    [LinkID]    UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

