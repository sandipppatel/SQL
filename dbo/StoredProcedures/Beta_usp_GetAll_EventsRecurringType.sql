CREATE PROCEDURE [Beta_usp_GetAll_EventsRecurringType]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 06/10/2019
-- Description	: Get All Record of dbo.EventsRecurringType
-- Parameters	: Exec [Beta_usp_GetAll_EventsRecurringType] 
-- =============================================
@CompanyID TINYINT=0
,@PageNo INT = 1
,@PageSize INT = 0
,@SearchString VARCHAR(100) = NULL
,@OrderBy VARCHAR(50) = 'EventsRecurringTypeID'
,@SortBy BIT = 0 --Asc=0 ,desc=1
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT EventsRecurringTypeID
			   ,RecurringTypeText
			   ,CompanyID			
		FROM EventsRecurringType WITH (NOLOCK)		
			WHERE CompanyID=@CompanyID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

