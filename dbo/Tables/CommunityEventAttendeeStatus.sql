CREATE TABLE [dbo].[CommunityEventAttendeeStatus] (
    [CommunityEventAttendeeStatusId] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityMemberId]              INT              NOT NULL,
    [CommunityEventId]               INT              NOT NULL,
    [EventTypeMasterId]              INT              NOT NULL,
    [CommunityEventSlotID]           INT              NULL,
    [StatusId]                       INT              NOT NULL,
    [StatusDateTime]                 DATETIME         NOT NULL,
    [IsCheckedIn]                    BIT              CONSTRAINT [DF_CommunityEventAttendeeStatus_IsCheckedIn] DEFAULT ((0)) NOT NULL,
    [CheckedInTime]                  DATETIME         NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityEventAttendeeStatus] PRIMARY KEY CLUSTERED ([CommunityEventAttendeeStatusId] ASC) WITH (FILLFACTOR = 90)
);


GO

