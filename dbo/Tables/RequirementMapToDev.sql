CREATE TABLE [dbo].[RequirementMapToDev] (
    [RequirementID]    INT              NULL,
    [DevRequirementID] INT              IDENTITY (1, 1) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL
);


GO

