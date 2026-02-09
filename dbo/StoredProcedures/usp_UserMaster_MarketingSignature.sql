CREATE PROCEDURE [usp_UserMaster_MarketingSignature] 
/*
	Author: Haresh 
	Created On :15-10-2015
	Decription : Insert User record to [usp_UserMaster_MarketingSignature] table......
	Parameters : ---
*/
(
	@Flag int =NULL,
	@UserID INT = 0,
	@ParentUserID NVARCHAR(2000) = ''	
)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON


	DECLARE @tblUserID AS TABLE(RowID INT,TempID INT)

	INSERT INTO @tblUserID
		  SELECT * FROM DelimitedSplit8K(@ParentUserID, ',')

		delete from @tblUserID where TempID=0

		DECLARE @min INT
		DECLARE @max INT
		DECLARE @TempID INT

		SELECT @min = MIN(rowID) FROM @tblUserID
		SELECT @max = MAX(rowID) FROM @tblUserID

    IF(@Flag=1)
		BEGIN
			update UserMarketingSignature set IsActive=0 where UserID=@UserID

			WHILE (@min <= @max)
			BEGIN
				SELECT @TempID = tempID FROM @tblUserID WHERE rowID = @min
				   UPDATE UserMarketingSignature set IsActive=1
						WHERE UserID = @UserID AND ParentUserID = @TempID
				SET @min = @min + 1
			END    
		END
	ELSE IF(@Flag=2)
		BEGIN
			WHILE (@min <= @max)
			  BEGIN
					SELECT @TempID = tempID FROM @tblUserID WHERE rowID = @min
					IF NOT EXISTS
					  (
						SELECT *
						FROM UserMarketingSignature
						WHERE UserID = @UserID
						  AND ParentUserID = @TempID
					  )
					  BEGIN
						INSERT INTO dbo.UserMarketingSignature
							(
							  UserID,
							  ParentUserID,
							  IsActive
							)
						  VALUES
							(
							  @UserID,
							  @TempID
							  ,0
							)
					  END
				SET @min = @min + 1			  
			END    
		END
	ELSE IF(@Flag=3)
		BEGIN
			DELETE FROM UserMarketingSignature
			WHERE UserID = @UserID
			  AND ParentUserID IN
			  (
			    SELECT TempID
			    FROM @tblUserID
			  )
		END


	select um.UserID,UM.DisplayUserName,RM.RoleName,UMs.ParentUserID,UMs.IsActive,ums.UserID as msUserID from UserMaster  UM
inner join RoleMaster RM on RM.RoleID=UM.RoleID
Left join UserMarketingSignature UMS on ums.ParentUserID=UM.UserID
and UMs.UserID=@UserID
where UM.IsActive=1 and UM.RoleID<>10
order by ums.ParentUserID desc
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

