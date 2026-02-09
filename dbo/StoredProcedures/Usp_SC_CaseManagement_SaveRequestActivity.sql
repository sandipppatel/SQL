

CREATE PROCEDURE [dbo].[Usp_SC_CaseManagement_SaveRequestActivity]
-- ================================================================================================          
-- Author  :         
-- Created on :           
-- Description : Save Request Activities      
-- Parameters : EXEC [Usp_SC_CaseManagement_SaveRequestActivity] @RequestID= 1071, @ClientID=4    
        
-- Update History :-        
 -- Updated By: Hrishikesh Nangare      
 -- Updated On: 05 Jun 25       
 -- Description: Added type based condition.         
-- ================================================================================================= 
@RequestID	INT,
@CreatedBy	INT,
@Description NVARCHAR(MAX),
@Type SMALLINT,
@IP	VARCHAR(30)
AS
BEGIN
	DECLARE @ID INT

	BEGIN TRAN

	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @UserName VARCHAR(500);

		IF(@Type = 3 OR @Type = 4)
		BEGIN
			SELECT @UserName = DisplayUserName from UserMaster WITH(NOLOCK) WHERE UserID=@CreatedBy;
			SET @Description = @Description + ' ' + @UserName + '.';
		END

		INSERT INTO [CaseManagementRequestActivity]
				(RequestID, CreatedBy, CreatedOn, [Description], [Type], [IP])
			VALUES
				(@RequestID, @CreatedBy, GETDATE(), @Description, @Type, @IP)
		SET @ID = @@IDENTITY			

		COMMIT TRAN
		SELECT @ID
	END TRY
    BEGIN CATCH
		ROLLBACK TRAN
		EXEC uspErrorHandling

	END CATCH

END

GO

