CREATE TABLE [dbo].[TalentChannel] (
    [TalentChannelID]     INT              IDENTITY (1, 1) NOT NULL,
    [DatabaseName]        VARCHAR (50)     NOT NULL,
    [DatabaseDisplayName] VARCHAR (50)     NOT NULL,
    [IsPrimary]           BIT              NOT NULL,
    [IsActive]            BIT              NOT NULL,
    [CreatedBy]           INT              NOT NULL,
    [CreatedDate]         DATETIME         NOT NULL,
    [ModifiedBy]          INT              NULL,
    [ModifiedDate]        DATETIME         NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TalentChannel] PRIMARY KEY CLUSTERED ([TalentChannelID] ASC) WITH (FILLFACTOR = 90)
);


GO

