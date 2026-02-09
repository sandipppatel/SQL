

CREATE PROCEDURE [dbo].[Usp_Requirement_AssignToUser] 
/*
Author		:	Haresh
Created ON.	:	09-NOV-2015
Description :	Get Requirement Assign to User
Parameter	:	exec [Usp_Requirement_AssignToUser]
				@RequirementIDs = NULL, 
Update By :Haresh Kyada
Desc -when assing requirement to user check reporting user as  secodary  TL and AM
			
*/
@Flag int=0,
@RequirementIDs VARCHAR(500) = NULL,
@XMLdata xml=null,
@CreateModifiedId int=0,
@ClientAccountID int=0,
@RoleID int =0
,@EmailBody varchar(max)=null
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

    IF @Flag=1
	BEGIN
		DECLARE @tblType TABLE
        (
          rowId INT,
          RequirementID INT
        )

		INSERT INTO @tblType
		SELECT *
		FROM DelimitedSplit8K(@RequirementIDs, ',')

		
		select RM.RequirementID
			,RM.RequirementCode
			,JTM.JobTitleText
			,CM.ClientName 
			,RST.UserID
			,RST.IsRequirementAssignedActive
			,RST.RequirementAssignDate				
		from RequirementMaster RM with(nolock)
			inner join JobTitleMaster JTM with(nolock)
				on jtm.jobtitleId=RM.jobtitleID
			inner join ClientMaster CM with(nolock)
				on CM.ClientID=RM.ClientID
			left join RequirementAssignTxn RST with(nolock)
				on RST.RequirementID=RM.RequirementID
			inner join @tblType tb on tb.RequirementID=RM.RequirementID
	END
	
	ELSE IF @Flag=2
		BEGIN
			select distinct UM.UserID,UM.DisplayUserName,RM.RoleName
			,(select count(RST.UserID)
				FROM RequirementAssignTxn rst where RequirementAssignDate>= dateadd(hour,-24,getdate()) AND  UserID=UM.UserID )as LastDay 
			from UserMaster UM with(nolock)
				inner join UserCompanyTxn uct with(nolock) 
					on uct.UserID=um.UserID
				inner join RoleMAster RM with(nolock)
					on RM.RoleID=UM.RoleID
			where um.isactive=1  
				and uct.IsActive=1
				and Um.RoleID in(8,14)
				and ((@RoleID not in(8,14) and  1=1)
				or (@RoleID in(8,14) and uct.ClientAccountTypeID=@ClientAccountID and 1=1)
				)
			order by UM.DisplayUserName asc
		END
	ELSE IF @Flag=3
		BEGIN
			
			DECLARE @TblUserNotification TABLE
			(
			  rowId INT identity,
			  UserID int,
			  SenderUserID int 
			)

			DECLARE @tblReq TABLE
			(
			  rowId INT identity,
			  RequirementID INT,
			  UserIDs varchar(500)
			)

			INSERT INTO @tblReq(RequirementID,UserIDs)
    			SELECT
					t.value('(RequirementID/text())[1]','int')AS RequirementID ,
					t.value('(UserIDs/text())[1]','nvarchar(2000)')AS UserIDs
				FROM
					@XMLdata.nodes('/Requirements/Requirement')AS TempTable(t)

			--loop through each req
			DECLARE @min INT,@max INT,@ReqID int,@usrID int,@UserIDs varchar(500)

			SELECT @min = MIN(rowid), @max = MAX(rowid)
				FROM @tblReq
			WHILE (@min <= @max)
			BEGIN

				declare @Emailbd varchar(max)=@EmailBody

				SELECT @ReqID = RequirementID,@UserIDs=UserIDs FROM @tblReq WHERE rowId = @min
				DECLARE @tblUser TABLE(rowId INT identity,UserID INT)
			
				INSERT INTO @tblUser(UserID)
					SELECT Item FROM DelimitedSplit8K(@UserIDs, ',')
					
					Delete from @tblUser Where UserID is null
				--check if assign exist then update deafult false for all user
				update RequirementAssignTxn set IsRequirementAssignedActive=0,ModifiedBy=@CreateModifiedId,ModifiedDate=GETDATE() where RequirementID=@ReqID
				--==============================================
			
				--loop through each user
				DECLARE @minu INT,@maxu INT
				SELECT @minu = MIN(rowid), @maxu = MAX(rowid) FROM @tblUser
				
				--print 'minu:'+str(@minu)
				--print 'maxu:'+str(@maxu)
				WHILE (@minu <= @maxu)
					BEGIN

						select @usrID=UserID from @tblUser where rowId=@minu
						
						if exists(select * from RequirementAssignTxn where UserID=@usrID and RequirementID=@ReqID)
							BEGIN
								update RequirementAssignTxn set IsRequirementAssignedActive=1,ModifiedBy=@CreateModifiedId,ModifiedDate=GETDATE() where RequirementID=@ReqID
								and UserID=@usrID
							END
						ELSE
							BEGIN
								insert into RequirementAssignTxn(RequirementID,UserID,IsRequirementAssignedActive,PriorityID,RequirementAssignDate,CreatedBy,CreatedDate,ModifiedBy,ModifiedDate)
								values(@ReqID,@usrID,1,2,GETDATE(),@CreateModifiedId,GETDATE(),@CreateModifiedId,GETDATE())

								insert @TblUserNotification(UserID,SenderUserID)
									select @usrID,@CreateModifiedId

							END
						--CHECK IF ASSIGN EXIST THEN UPDATE ELSE 
						--CODE ADDED BY : HARESH KYADA 
						--REPORTING USER AS SECODARY TL AND AM
						DECLARE @TeamLeadID INT=NULL
						DECLARE @AccountManagerID INT=NULL

						SELECT @TeamLeadID=ura.ParentUserID 
						,@AccountManagerID=uratl.ParentUserID
							FROM UserMaster UM WITH(NOLOCK)
								LEFT JOIN UserReportAuthority URA WITH(NOLOCK) ON URA.UserID=um.UserID
								LEFT JOIN UserReportAuthority URATL WITH(NOLOCK)ON URATL.UserID=ura.ParentUserID
							WHERE um.IsActive=1 and um.UserID=@usrID

						DECLARE @IsInsert INT=0
						SET @IsInsert=ISNULL(@TeamLeadID,ISNULL(@AccountManagerID,0))
						IF(@IsInsert<>0)
							BEGIN
								IF NOT EXISTS(SELECT * FROM RequirementSecondaryUserTxn WITH(NOLOCK) WHERE RequirementID=@ReqID
									AND TeamLeadID=@TeamLeadID)
									BEGIN
										INSERT INTO RequirementSecondaryUserTxn(RequirementID,TeamLeadID,AccountManagerID)
											VALUES(@ReqID,@TeamLeadID,@AccountManagerID)
									END
							END
						
						--End of code added


						SET @minu = @minu + 1
						set @usrID=null
						
					END
					--added by :Haresh 
					--secondary TL and AM 
					--delete isrequirementAssing in not active 
					DELETE FROM RequirementSecondaryUserTxn WHERE TeamLeadID in (
					SELECT ura.ParentUserID FROM RequirementAssignTxn rat WITH(NOLOCK)
						INNER JOIN UserReportAuthority ura WITH(NOLOCK) 
							ON rat.UserID=ura.UserID
					WHERE RequirementID=@ReqID and IsRequirementAssignedActive=0)
					and RequirementID=@ReqID
					--end of code
					
					--set notification Email Code

					if(( select count(0) from @TblUserNotification)>0)
						begin
							declare @EmailAddress varchar(max)=null
							select @EmailAddress=STUFF((select +';'+   um.UserEmail from UserMaster um with(nolock)
								 inner join  @TblUserNotification un
									on un.UserID=um.UserID
									where um.IsActive=1
									FOR XML PATH('')
									), 1, 1, ''
								  )
							declare @reqCode varchar(50)
							select @reqCode=RequirementCode from RequirementMaster with(nolock) where RequirementId=@ReqID
							declare @url varchar(1000)='https://www.sourcepros.com/Requirement/Details/'+rtrim(ltrim(str(@ReqID)))
							set @Emailbd= REPLACE(@Emailbd, '#pageLink#' , @url)
							set @Emailbd=REPLACE(@Emailbd,'#ReqCode#',@reqCode)
							DECLARE @ID INT
							exec usp_IU_EmailNotificationToUser 
								@EmailTo=@EmailAddress,
								@EmailBCC =NULL,
								@EmailCC =NULL,
								@EmailSubject ='New Requirement is Assign',
								@EmailBody =@Emailbd,
								@FromEmailID =NULL,
								@SenderUserID=@CreateModifiedId,
								@ID = @ID OUTPUT
							
							delete from @TblUserNotification
						end
					--end of notification email
						
					--select @EmailAddress


					
					delete from @tblUser
				SET @min = @min + 1
			END
		END
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

