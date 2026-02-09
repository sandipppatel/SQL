CREATE PROCEDURE [Beta_Usp_Career_Get_ContactMasterVariables]
-- =============================================
-- Author		: Drashti Patel
-- Create date	: 6th July 2020
-- Description	: Get Record of dbo.ContactColumnValueTxn
--Parameters	: Exec [Beta_Usp_Career_Get_ContactMasterVariable] 25
-- =============================================
@ContactID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT CCT.ColumnField,
                    CCT.ColumnName,
                    CCT.ContactColumnID,
                    CCVT.ContactColumnValueID,
                    CCVT.ColumnValue,
				CM.ContactID
             FROM ContactMaster CM WITH (NOLOCK)
                  INNER JOIN ContactColumnTxn CCT WITH (NOLOCK) ON CCT.ContactListID = CM.ContactListID
                  LEFT JOIN ContactColumnValueTxn CCVT WITH (NOLOCK) ON CCVT.ContactColumnID = CCT.ContactColumnID
                                                                        AND CCVT.ContactID = CM.ContactID
             WHERE CM.ContactID = @ContactID;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

