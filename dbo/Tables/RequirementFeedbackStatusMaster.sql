CREATE TABLE [dbo].[RequirementFeedbackStatusMaster] (
    [RequirementFeedbackStatusMasterId] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementFeedbackStatusText]     VARCHAR (150)    NOT NULL,
    [LinkID]                            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementFeedbackStatusMaster] PRIMARY KEY CLUSTERED ([RequirementFeedbackStatusMasterId] ASC) WITH (FILLFACTOR = 90)
);


GO

