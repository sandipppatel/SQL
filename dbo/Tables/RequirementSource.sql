CREATE TABLE [dbo].[RequirementSource] (
    [RequirementSourceID] INT              IDENTITY (1, 1) NOT NULL,
    [Name]                VARCHAR (50)     NOT NULL,
    [Description]         VARCHAR (500)    NULL,
    [IsActive]            BIT              NOT NULL,
    [CreatedDate]         DATETIME         NOT NULL,
    [CreatedBy]           INT              NOT NULL,
    [ModifiedDate]        DATETIME         NULL,
    [ModifiedBy]          INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PKRequirementSource] PRIMARY KEY CLUSTERED ([RequirementSourceID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

