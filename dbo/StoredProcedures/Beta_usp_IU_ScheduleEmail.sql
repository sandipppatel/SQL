

CREATE PROCEDURE [Beta_usp_IU_ScheduleEmail]
	-- =============================================
	-- Author		: HARESH KYADA
	-- Create date	: 07-10-2016
	-- Description	: Get  SCHEDULE
	--Parameters	: Exec [usp_IU_ScheduleEmail] 1
	-- =============================================
	@ScheduleID INT = NULL
	,@ScheduleEmailID int = NULL
	,@FromEmailID int = NULL
	,@EmailTo varchar(max)= NULL
	,@EmailCC varchar(max)= NULL
	,@EmailBCC varchar(max)= NULL
	,@SubjectLine varchar(max)= NULL
	,@EmailBody varchar(max)= NULL
	,@CompanyID TINYINT=NULL
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		IF not exists(select * from ScheduleEmail where ScheduleId=@ScheduleID)
			begin
				insert into ScheduleEmail(EmailTo
				,EmailCC
				,EmailBCC
				,SubjectLine
				,EmailBody
				,FromEmailID
				,ScheduleId
				,CompanyID 	)			
			values(@EmailTo
				,@EmailCC
				,@EmailBCC
				,@SubjectLine
				,@EmailBody
				,@FromEmailID
				,@ScheduleId
				,@CompanyID )				
				
			end 
		else
			begin
				UPDATE ScheduleEmail 
					SET EmailTo = @EmailTo
					,EmailCC=@EmailCC
					,EmailBCC=@EmailBCC
					,SubjectLine=@SubjectLine
					,FromEmailID=@FromEmailID
					,EmailBody=@EmailBody
					,CompanyID=@CompanyID				
				WHERE ScheduleId=@ScheduleID
		End		
		select @ScheduleID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

