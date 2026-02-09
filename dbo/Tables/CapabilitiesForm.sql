CREATE TABLE [dbo].[CapabilitiesForm] (
    [CapabilitiesFormId] INT              IDENTITY (1, 1) NOT NULL,
    [StartTime]          DATETIME         NOT NULL,
    [CompletionTime]     DATETIME         NOT NULL,
    [Email]              NVARCHAR (255)   NOT NULL,
    [FullName]           NVARCHAR (50)    NOT NULL,
    [JobTitle]           NVARCHAR (255)   NOT NULL,
    [Department]         NVARCHAR (255)   NOT NULL,
    [JobRole]            NVARCHAR (255)   NOT NULL,
    [SaChampion]         NVARCHAR (100)   NULL,
    [PpConnection]       NVARCHAR (100)   NULL,
    [HiringConcern]      NVARCHAR (100)   NULL,
    [LearnHopeData]      NVARCHAR (MAX)   NULL,
    [CreatedDate]        DATETIME         CONSTRAINT [DF_CapabilitiesForm_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CapabilitiesForm] PRIMARY KEY CLUSTERED ([CapabilitiesFormId] ASC) WITH (FILLFACTOR = 90)
);


GO

