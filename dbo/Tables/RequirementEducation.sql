CREATE TABLE [dbo].[RequirementEducation] (
    [RequirementEducationID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]          INT              NULL,
    [UserID]                 INT              NULL,
    [ModifiedBy]             INT              NULL,
    [Degree]                 VARCHAR (250)    NULL,
    [DegreeName]             VARCHAR (250)    NULL,
    [DegreeAbbrv]            VARCHAR (250)    NULL,
    [CreatedDate]            DATETIME         NULL,
    [ModifiedDate]           DATETIME         NULL,
    [DegreeCategory]         VARCHAR (MAX)    NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__Requirem__E186E078C6720C6C] PRIMARY KEY CLUSTERED ([RequirementEducationID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK__Requireme__Modif__40E37748] FOREIGN KEY ([ModifiedBy]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [FK__Requireme__Requi__41D79B81] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK__Requireme__UserI__42CBBFBA] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [iX_RequirementID]
    ON [dbo].[RequirementEducation]([RequirementID] ASC) WITH (FILLFACTOR = 85);


GO

