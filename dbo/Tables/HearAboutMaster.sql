CREATE TABLE [dbo].[HearAboutMaster] (
    [HearAboutID]   INT              IDENTITY (1, 1) NOT NULL,
    [HearAboutText] VARCHAR (100)    NOT NULL,
    [CompanyID]     INT              NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_HearAboutMaster] PRIMARY KEY CLUSTERED ([HearAboutID] ASC) WITH (FILLFACTOR = 90)
);


GO

