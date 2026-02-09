CREATE TABLE [dbo].[AgeGroupSupportMaster] (
    [AgeGroupSupportID] TINYINT          IDENTITY (1, 1) NOT NULL,
    [Description]       VARCHAR (100)    NOT NULL,
    [IsActive]          BIT              CONSTRAINT [DF_AgeGroupSupportMaster_IsActive] DEFAULT ((1)) NULL,
    [CreatedDate]       DATETIME         CONSTRAINT [DF_AgeGroupSupportMaster_CreatedDate] DEFAULT (getdate()) NULL,
    [CreatedBy]         INT              NULL,
    [ModifiedDate]      DATETIME         NULL,
    [ModifiedBy]        INT              NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AgeGroupSupportMaster] PRIMARY KEY CLUSTERED ([AgeGroupSupportID] ASC) WITH (FILLFACTOR = 90)
);


GO

