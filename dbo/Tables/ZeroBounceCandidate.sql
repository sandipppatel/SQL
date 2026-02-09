CREATE TABLE [dbo].[ZeroBounceCandidate] (
    [StagingID]              INT            IDENTITY (1, 1) NOT NULL,
    [EmailAddress]           NVARCHAR (255) NULL,
    [ZeroBounceStatusText]   NVARCHAR (150) NULL,
    [ZB_SubStatus]           NVARCHAR (100) NULL,
    [ZB_Account]             NVARCHAR (255) NULL,
    [ZB_Domain]              NVARCHAR (255) NULL,
    [ZB_FirstName]           NVARCHAR (255) NULL,
    [ZB_LastName]            NVARCHAR (255) NULL,
    [ZB_Gender]              NVARCHAR (50)  NULL,
    [ZB_FreeEmail]           BIT            NULL,
    [ZB_MXFound]             BIT            NULL,
    [ZB_MXRecord]            NVARCHAR (255) NULL,
    [ZB_SMTPProvider]        NVARCHAR (255) NULL,
    [ZB_DidYouMean]          NVARCHAR (255) NULL,
    [ZeroBounceQualityScore] DECIMAL (5, 2) NULL,
    [LoadedDate]             DATETIME       DEFAULT (getdate()) NOT NULL,
    PRIMARY KEY CLUSTERED ([StagingID] ASC) WITH (FILLFACTOR = 90)
);


GO

