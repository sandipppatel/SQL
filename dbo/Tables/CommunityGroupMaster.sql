CREATE TABLE [dbo].[CommunityGroupMaster] (
    [CommunityGroupID]  INT              IDENTITY (1, 1) NOT NULL,
    [GroupName]         VARCHAR (100)    NOT NULL,
    [CreatedBy]         INT              NOT NULL,
    [Createddate]       DATETIME         NOT NULL,
    [ModifiedBy]        INT              NULL,
    [ModifiedDate]      DATETIME         NULL,
    [IsActive]          BIT              CONSTRAINT [DF_CommunityGroupMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [CommunityClientID] INT              NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    [GroupDescription]  VARCHAR (1000)   NULL,
    CONSTRAINT [PK_CommunityGroupMaster] PRIMARY KEY CLUSTERED ([CommunityGroupID] ASC) WITH (FILLFACTOR = 90)
);


GO

