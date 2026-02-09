CREATE TABLE [dbo].[RemoteOptionTypeMaster] (
    [RemoteOptionTypeID] INT              IDENTITY (1, 1) NOT NULL,
    [DisplayText]        NVARCHAR (50)    NOT NULL,
    [Description]        NVARCHAR (255)   NULL,
    [DisplayCaption]     NVARCHAR (50)    NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    [IsActive]           BIT              NULL,
    CONSTRAINT [PK_RemoteOptionMaster] PRIMARY KEY CLUSTERED ([RemoteOptionTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

