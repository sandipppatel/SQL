CREATE TABLE [dbo].[ClubMaster] (
    [ClubID]    INT              IDENTITY (1, 1) NOT NULL,
    [ClubName]  VARCHAR (100)    NOT NULL,
    [CompanyID] TINYINT          NOT NULL,
    [LinkID]    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClubMaster_1] PRIMARY KEY CLUSTERED ([ClubID] ASC) WITH (FILLFACTOR = 90)
);


GO

