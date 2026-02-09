
CREATE PROCEDURE[Usp_SC_UserApproval_Notification]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 14th SEPT 2022
-- Description	: User Approval
-- =============================================
AS
     BEGIN
         BEGIN TRY
            SET NOCOUNT ON;
            
			IF OBJECT_ID('tempdb..#tblUser')IS NOT NULL
				BEGIN
						DROP TABLE #tblUser
				END
		
			DECLARE @ID INT=0
			DECLARE @Min INT
			DECLARE @Max INT	
			DECLARE @UserApprovalTxnID INT=0			
			DECLARE @Emailto VARCHAR(255) = null
			DECLARE @FirstName VARCHAR(255) = null
			DECLARE @ClientName VARCHAR(255) = null
			DECLARE @UserEmail VARCHAR(255) = null
			DECLARE @Phone VARCHAR(25) = null

			DECLARE @FromEmailID INT=1
			DECLARE @SenderUserID INT=1
			DECLARE @CompanyID INT=1

			SELECT @Emailto=KeyValue FROM appconfig WITH(NOLOCK)
			WHERE KeyText='TalentArbor.EmailTo.UserApproval'

			DECLARE @Body VARCHAR(MAX),@Subject VARCHAR(1024)
		
			SELECT @Body=Body,@Subject=[Subject] FROM TenantTemplateTxn WITH(NOLOCK) WHERE Title='User Approval Process'
				
			SELECT RowNum=ROW_NUMBER()OVER(ORDER BY UAT.UserApprovalTxnID DESC)
				,UAT.UserApprovalTxnID
				,UAT.UserID
				,UAT.StatusID			
				,UM.DisplayUserName
				,Um.UserEmail
				,UM.WorkPhone
				,CM.ClientName
			INTO #tblUser
			FROM UserApprovalTxn UAT WITH(NOLOCK)	
				INNER JOIN UserMaster UM WITH(NOLOCK)				
					ON UM.UserID=UAT.UserID
				INNER JOIN ClientUserTxn CUT WITH(NOLOCK)
					ON CUT.UserID=UM.UserID									
				INNER JOIN ClientMaster CM WITH(NOLOCK)
					ON CM.ClientID=CUT.ClientID
			WHERE UAT.StatusID=1 --PENDING
				AND DATEDIFF(HOUR, UAT.LastReminderDate, GetDate()) IN (4)		
				ORDER BY UAT.UserApprovalTxnID DESC

		
			SELECT @Min = 1, @Max = COUNT(RowNum)
			FROM #tblUser
        
			WHILE (@Min <= @Max)
				BEGIN
					SELECT @UserApprovalTxnID = UserApprovalTxnID,
						@FirstName = DisplayUserName
						,@ClientName=ClientName
						,@UserEmail=UserEmail
						,@Phone=WorkPhone
					FROM #tblUser
					WHERE rowId = @Min

					UPDATE UserApprovalTxn SET LastReminderDate=GETDATE() WHERE UserApprovalTxnID=@UserApprovalTxnID

					DECLARE @EmailBody VARCHAR(MAX)= NULL;
				
					SET @EmailBody=@Body	 
					SET @EmailBody = REPLACE(@EmailBody,'#UserName#',ISNULL(@FirstName,''))									 
					SET @EmailBody = REPLACE(@EmailBody,'#ClientName#',ISNULL(@ClientName,''))
					SET @EmailBody = REPLACE(@EmailBody,'#UserEmail#',ISNULL(@UserEmail,''))									 
					SET @EmailBody = REPLACE(@EmailBody,'#Phone#',ISNULL(@Phone,''))		
				
					IF(@UserApprovalTxnID>0)
						BEGIN
							EXEC Usp_SC_IU_EmailNotificationToUser      
								@EmailTo
								,NULL
								,NULL
								,@Subject
								,@EmailBody
								,@FromEmailID
								,@SenderUserID
								,@CompanyID
								,NULL
								,NULL
								,NULL
								,@ID OUTPUT
						 END   
					SET @Min = @Min+1                               
					
				END
			DROP TABLE #tblUser

         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

