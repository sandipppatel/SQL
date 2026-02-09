CREATE TABLE [dbo].[TimezoneW] (
    [Id]                         INT              NOT NULL,
    [Identifier]                 NVARCHAR (100)   NULL,
    [StandardName]               NVARCHAR (100)   NULL,
    [DisplayName]                NVARCHAR (100)   NULL,
    [DaylightName]               NVARCHAR (100)   NULL,
    [SupportsDaylightSavingTime] BIT              NULL,
    [BaseUtcOffsetSec]           INT              NULL,
    [IsActive]                   BIT              CONSTRAINT [DF_Timezone_IsActive1] DEFAULT ((0)) NOT NULL,
    [ShortName]                  VARCHAR (20)     NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_Timezone2] PRIMARY KEY CLUSTERED ([Id] ASC) WITH (FILLFACTOR = 90)
);


GO

