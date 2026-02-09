CREATE TABLE [dbo].[SupportServicesMaster] (
    [SupportSvrID] INT              IDENTITY (1, 1) NOT NULL,
    [Services]     VARCHAR (255)    NOT NULL,
    [IsActive]     BIT              CONSTRAINT [DF_SupportServicesMaster_IsActive] DEFAULT ((1)) NULL,
    [CreatedDate]  DATETIME         CONSTRAINT [DF__SupportServicesMaster__CreatedDate] DEFAULT (getdate()) NULL,
    [CreatedBy]    INT              NULL,
    [ModifiedDate] DATETIME         NULL,
    [ModifiedBy]   INT              NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SupportServicesMaster] PRIMARY KEY CLUSTERED ([SupportSvrID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

