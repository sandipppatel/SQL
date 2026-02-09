CREATE TABLE [dbo].[LeaveTypeMaster] (
    [LeaveTypeID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [LeaveTypeText] VARCHAR (50)     NOT NULL,
    [CompanyID]     TINYINT          CONSTRAINT [DF_LeaveTypeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [Pk_LeaveTypeMaster] PRIMARY KEY CLUSTERED ([LeaveTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

