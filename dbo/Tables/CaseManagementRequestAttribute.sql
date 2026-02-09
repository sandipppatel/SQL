CREATE TABLE [dbo].[CaseManagementRequestAttribute] (
    [CaseManagementRequestAttributeID] INT            IDENTITY (1, 1) NOT NULL,
    [RequestID]                        INT            NOT NULL,
    [AttributeName]                    VARCHAR (100)  NOT NULL,
    [AttributeValue]                   NVARCHAR (500) NULL,
    CONSTRAINT [PK__CaseMana__983580D47C92E7FA] PRIMARY KEY CLUSTERED ([CaseManagementRequestAttributeID] ASC),
    CONSTRAINT [FK_CaseManagementRequestAttribute_Request] FOREIGN KEY ([RequestID]) REFERENCES [dbo].[CaseManagementRequest] ([RequestID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

