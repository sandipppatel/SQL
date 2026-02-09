CREATE TABLE [dbo].[ActionMaster] (
    [ActionID]          INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ActionName]        VARCHAR (50)     NOT NULL,
    [ActionDescription] VARCHAR (255)    NULL,
    [DisplayOrder]      INT              NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_ActionMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    [SMSText]           VARCHAR (255)    NULL,
    CONSTRAINT [PK_ActionMaster] PRIMARY KEY CLUSTERED ([ActionID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

 
 --print '-------------------------------  ADD TRIGGER FOR ACTION MASTER ---------------------------------------------------'

CREATE TRIGGER [dbo].[Trigger_ActionMaster] ON [dbo].[ActionMaster]
INSTEAD OF DELETE
AS
SET NOCOUNT ON
RAISERROR ('DELETE to the ActionMaster table is not allowed', 16, 1)

GO

