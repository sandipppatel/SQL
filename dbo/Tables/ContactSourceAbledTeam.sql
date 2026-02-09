CREATE TABLE [dbo].[ContactSourceAbledTeam] (
    [ContactSourceAbledID] INT              IDENTITY (1, 1) NOT NULL,
    [DisplayName]          VARCHAR (100)    NOT NULL,
    [WorkPhone]            VARCHAR (25)     NOT NULL,
    [Email]                VARCHAR (255)    NOT NULL,
    [ProfilePic]           VARBINARY (MAX)  NULL,
    [IsActive]             BIT              CONSTRAINT [DF_ContactSourceAbledTeam_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ContactSourceAbledTeam] PRIMARY KEY CLUSTERED ([ContactSourceAbledID] ASC) WITH (FILLFACTOR = 90)
);


GO

