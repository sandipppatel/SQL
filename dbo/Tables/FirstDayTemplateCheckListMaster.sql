CREATE TABLE [dbo].[FirstDayTemplateCheckListMaster] (
    [FirstDayTemplateCheckListID] INT              IDENTITY (1, 1) NOT NULL,
    [FirstDayTemplateID]          INT              NULL,
    [Description]                 VARCHAR (512)    NULL,
    [IsActive]                    BIT              CONSTRAINT [DF_FirstDayTemplateCheckListMaster_IsActive] DEFAULT ((1)) NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FirstDayTemplateCheckListMaster] PRIMARY KEY CLUSTERED ([FirstDayTemplateCheckListID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_FirstDayTemplateCheckListMaster_FirstDayTemplateMaster] FOREIGN KEY ([FirstDayTemplateID]) REFERENCES [dbo].[FirstDayTemplateMaster] ([FirstDayTemplateID])
);


GO

