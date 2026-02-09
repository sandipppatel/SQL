
/*
-- =============================================
	--Author		: Prem
	--Created On	: 6/09/2025
	-- Description	: Generate Ticket from PA
	--Parameters	: 
	--Parameters	: 
	/*
Declare @DueDate DateTime;
Set @DueDate = GetDate();
EXEC USP_SC_CaseManagement_GenerateTicket_PA
@PriorityID = 204, --High
@EntityID  = 227, --Client Request
@RequestTypeID = 1204, --Client Communication 
@StatusID = 208, --Open
@Subject  = 'Test Subject',
@FromEmail = 'namy@rangam.com',
@DueDate = @DueDate,
@Note= 'Test note',
@CCEmail = '',
@CandidateEmail = NULL,
@EmailReceiveFromSvcHeaderId =9205,
@EmailReceiveFromSvcId =6731356,
@RequestID =0;
*/
	-- =============================================
*/

CREATE PROCEDURE [dbo].[USP_SC_CaseManagement_GenerateTicket_PA]
    @PriorityID INT,
    @EntityID INT,
    @RequestTypeID INT,
    @Subject NVARCHAR(255),
    @FromEmail NVARCHAR(255),
    @DueDate DATETIME,
    @Note NVARCHAR(MAX),
    @CCEmail NVARCHAR(MAX) = NULL,
    @CandidateEmail NVARCHAR(255) = NULL,
    @StatusID INT,
	@EmailReceiveFromSvcHeaderId int =0,
	@EmailReceiveFromSvcId int =0,
	@ClientID INT =4,
	@CategoryID INT = 1,
    @RequestID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;

    BEGIN TRY
        -- 1. Get IDs:
           DECLARE  @CreatedByUserID INT, @CandidateID INT, @CaseManagementTicketCategoryMasterID INT;
		DECLARE @CreatedByName NVARCHAR(255), @OwnerShipName NVARCHAR(255), @AssignedToName NVARCHAR(200);
		   DECLARE @OwnerShipID INT;

		 
		DECLARE  @StagesID INT;
		SET @CaseManagementTicketCategoryMasterID = 1; --General
		

 SELECT @StagesID=  MasterListID from CaseManagementMasterList  WHERE ClientID = 4 AND [name]='stages' and CaseManagementTicketCategoryMasterID= @CaseManagementTicketCategoryMasterID and [Value] = 'Recognize Request';



        SELECT @CreatedByUserID = UserID, @CreatedByName = DisplayUserName FROM UserMaster WHERE IsActive = 1 AND UserEmail = @FromEmail;
        PRINT 'CreatedByUserID: ' + ISNULL(CAST(@CreatedByUserID AS VARCHAR(10)), 'NULL');

		
        SET @OwnerShipID = @CreatedByUserID;
		SET @OwnerShipName = @CreatedByName;
        PRINT 'OwnerShipID: ' + ISNULL(CAST(@OwnerShipID AS VARCHAR(10)), 'NULL');


        -- Check for NULLs and handle errors
        IF @PriorityID IS NULL OR @EntityID IS NULL OR @RequestTypeID IS NULL OR @StatusID IS NULL OR @CreatedByUserID IS NULL
        BEGIN
            PRINT 'Error: One or more required IDs not found.';
            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Check for CandidateID using EXISTS
        IF @CandidateEmail IS NOT NULL AND EXISTS (SELECT 1 FROM CandidateMaster WHERE Email = @CandidateEmail)
        BEGIN
            SELECT @CandidateID = CandidateID FROM CandidateMaster WHERE Email = @CandidateEmail;
            PRINT 'CandidateID: ' + ISNULL(CAST(@CandidateID AS VARCHAR(10)), 'NULL');
        END;

       
        -- 2. Get AssignedTo User IDs
        DECLARE @AssignedToUserIDs VARCHAR(100) = NULL;

		  SET @AssignedToUserIDs = CAST(@CreatedByUserID AS VARCHAR(100)) ;
		SET @AssignedToName = @CreatedByName;

        --IF @RequestTypeID IS NOT NULL
        --BEGIN
        --    SELECT @AssignedToUserIDs = AssignedTo FROM CaseManagementRequestType WHERE RequestTypeID = @RequestTypeID;
        --    PRINT 'AssignedToUserIDs: ' + ISNULL(@AssignedToUserIDs, 'NULL');
        --END;

    
        ---- Fetch AssignedToName (handling single ID, multiple IDs, and NULL)
        --IF @AssignedToUserIDs IS NULL
        --BEGIN
        --    SET @AssignedToName = NULL;
        --END
        --ELSE IF CHARINDEX(',', @AssignedToUserIDs) > 0
        --BEGIN
        --    -- Multiple IDs (comma-separated), using STRING_AGG for SQL Server 2022
        --    SELECT @AssignedToName = STRING_AGG(DisplayUserName, ', ') WITHIN GROUP (ORDER BY UserID)
        --    FROM UserMaster
        --    WHERE UserID IN (SELECT value FROM STRING_SPLIT(@AssignedToUserIDs, ','));
        --END
        --ELSE
        --BEGIN
        --    -- Single ID
        --    SELECT @AssignedToName = DisplayUserName
        --    FROM UserMaster
        --    WHERE UserID = @AssignedToUserIDs;
        --END


        -- 3. Call SaveCase and capture RequestID:
        DECLARE @TempRequestID TABLE (ID INT);
        INSERT INTO @TempRequestID
        EXEC Usp_SC_CaseManagement_SaveCase
		 @ClientID = @ClientID,
		 @RequestID =0,              
		 @CategoryID= @CategoryID,              
		 @RequestTypeID =@RequestTypeID,              
		 @EntityID = @EntityID,              
		 @PriorityID = @PriorityID,              
		 @StagesID =@StagesID,              
		 @StatusID = @StatusID,              
		 @CreatedByID = @CreatedByUserID,              
		 @OwnerShipID =@OwnerShipID,              
		 @CC =@CCEmail,              
		 @DueDate = @DueDate,              
		 @CandidateID =@CandidateID,              
		 @Note =NULL,              
		 @AssignedToIDs =@AssignedToUserIDs,              
		 @CandidateName =Null,              
		 @OwnerShipName =@OwnerShipName,              
		 @CreatedByName =@CreatedByName,              
		 @AssignedToName =@AssignedToName,             
		 @RequestFrom =@CandidateEmail,
		 @CompanyID  = 1;



        -- Retrieve the RequestID from the table variable:
        SELECT @RequestID = ID FROM @TempRequestID;
        PRINT 'RequestID from Temp table: ' + ISNULL(CAST(@RequestID AS VARCHAR(10)), 'NULL');

        -- 4. Call SaveCaseDetail:
      
        DECLARE @MessageRequestTypeControlID INT;
       -- SELECT @MessageRequestTypeControlID = RequestTypeControlID FROM CaseManagementRequestTypeControl WHERE Label = 'Message';

		SELECT  @MessageRequestTypeControlID =  RTC.RequestTypeControlID 
		FROM CaseManagementRequestTypeControl RTC INNER JOIN CaseManagementRequestTypeTitle RTT
		ON RTC.RequestTypeTitleID = RTT.RequestTypeTitleID 
		where RTC.ClientID = @ClientID and Label = 'Message' and RTT.RequestTypeID = @RequestTypeID;

    EXEC Usp_SC_CaseManagement_SaveCaseDetail
            @RequestID = @RequestID,
            @Key = @MessageRequestTypeControlID,
            @Value = @Note,
            @CreatedBy = @CreatedByUserID,
            @File = NULL;
			

        -- 5. Call SaveRequestActivity:
        EXEC Usp_SC_CaseManagement_SaveRequestActivity
            @RequestID = @RequestID,
            @CreatedBy = @CreatedByUserID,
            @Description = 'Case Created',
            @Type = 1,
            @IP = '127.0.0.1';
		

        -- 6. Call SaveRequestNotification:
        EXEC [Usp_SC_CaseManagement_SaveRequestNotification]

		@RequestID = @RequestID, 
		@CreatedByID = @CreatedByUserID,    
		@AssignedTo = @AssignedToUserIDs,  
		@OwnerID = @OwnerShipID, 
		@CC = @CCEmail,   
		@DueDate = @DueDate,
		@CandidateID = @CandidateID,   
		@SatusID = @StatusID,  
		@Status ='Open',    
		@PriorityID = @PriorityID,
		@Priority = 'High',  
		@AccceptedBy=null,    
		@RejectedBy =null,    
		@ForwardedBy =null,    
		@Type ='Created',    
		@ForwardedReason=null,    
		@ForwardedTo =null,    
		@ForwardedCC=null,    
		@RejectedReason=null,    
		@ClientName=NULL,    
		@SubType=NULL ;           
         

		 -- Handle Email Attachments
        IF ISNULL(@EmailReceiveFromSvcHeaderId, 0) > 0
        BEGIN
            UPDATE EmailReceiveFromSvcHeader
            SET RequestID = @RequestID
            WHERE EmailReceiveFromSvcHeaderID = @EmailReceiveFromSvcHeaderId;

            IF OBJECT_ID('tempdb..#AttachmentList') IS NOT NULL DROP TABLE #AttachmentList;

            SELECT 
                EmailReceiveFromSvcAttachmentID,
                AttachmentName,
                AttachedDocument,
                ROW_NUMBER() OVER (ORDER BY EmailReceiveFromSvcAttachmentID) AS RowNum
            INTO #AttachmentList
            FROM SOURCEPROS.dbo.EmailReceiveFromSvcAttachment
            WHERE EmailReceiveFromSvcID = @EmailReceiveFromSvcId;

            DECLARE 
                @MaxRow INT = (SELECT MAX(RowNum) FROM #AttachmentList),
                @CurrentRow INT = 1,
                @EmailReceiveFromSvcAttachmentID INT,
                @AttachmentKey INT,
                @AttachmentName NVARCHAR(MAX),
                @AttachmentFile VARBINARY(MAX);

            SELECT @AttachmentKey = RTC.RequestTypeControlID
            FROM CaseManagementRequestTypeControl RTC
            INNER JOIN CaseManagementRequestTypeTitle RTT ON RTC.RequestTypeTitleID = RTT.RequestTypeTitleID
            WHERE RTC.ClientID = @ClientID AND Label = 'Attachment' AND RTT.RequestTypeID = @RequestTypeID;

            WHILE @CurrentRow <= @MaxRow
            BEGIN
                SELECT 
                    @EmailReceiveFromSvcAttachmentID = EmailReceiveFromSvcAttachmentID,
                    @AttachmentName = AttachmentName,
                    @AttachmentFile = AttachedDocument
                FROM #AttachmentList 
                WHERE RowNum = @CurrentRow;

                EXEC Usp_SC_CaseManagement_SaveCaseDetail
                    @RequestID = @RequestID,
                    @Key = @AttachmentKey,
                    @Value = @AttachmentName,
                    @CreatedBy = @CreatedByUserID,
                    @File = @AttachmentFile;

                SET @CurrentRow += 1;
            END
        END

        SELECT @RequestID AS RequestID;

        PRINT 'Final RequestID: ' + ISNULL(CAST(@RequestID AS VARCHAR(10)), 'NULL');
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

GO

