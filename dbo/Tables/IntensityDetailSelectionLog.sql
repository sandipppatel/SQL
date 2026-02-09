CREATE TABLE [dbo].[IntensityDetailSelectionLog] (
    [IntensityDetailLogID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [IntensityDetailID]    INT              NULL,
    [SelectionID]          INT              NULL,
    [IntensityMasterID]    INT              NULL,
    [UserID]               INT              NULL,
    [ResumeStatus]         INT              NULL,
    [IntensityComment]     VARCHAR (500)    NULL,
    [CommentDate]          DATETIME         NULL,
    [CommentBy]            INT              NULL,
    [CompanyID]            TINYINT          NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_IntensityDetailSelectionLog] PRIMARY KEY CLUSTERED ([IntensityDetailLogID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

