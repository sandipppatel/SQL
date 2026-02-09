CREATE TABLE [dbo].[DeactivateReasonMaster] (
    [DeactivateReasonID] INT              IDENTITY (1, 1) NOT NULL,
    [DeactivateReason]   VARCHAR (250)    NULL,
    [IsActive]           BIT              NULL,
    [CompanyID]          INT              NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([DeactivateReasonID] ASC) WITH (FILLFACTOR = 85)
);


GO

