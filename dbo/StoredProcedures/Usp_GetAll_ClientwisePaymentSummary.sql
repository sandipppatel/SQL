
CREATE PROCEDURE [Usp_GetAll_ClientwisePaymentSummary]
-- =============================================
-- Author: Shailesh Desai
-- Create date	: 06-03-2017
-- Description	: get Client Wise Payment List.....
--Parameters	: Exec [Usp_GetAll_ClientwisePaymentSummary]
-- =============================================
@PageNo   INT = 1,
@PageSize INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
             SELECT CM.FinanceClientID AS ClientID,
                    CM.ClientName,
                    Email  =
					    (
						   SELECT TOP 1 Email
						   FROM ClientMaster CM1 WITH (NOLOCK)
							   INNER JOIN FinanceSourceProsClientMapping Map WITH (NOLOCK) ON Map.ClientID = CM1.ClientID
						   WHERE Map.FinanceClientID = CM.FinanceClientID
					    ),
                    --ISNULL(SUM(CPD.InvPaymentAmount), 0) AS PaymentAmount, 					
					PaymentAmount = (Select ISNULL(SUM(CPM1.PaymentAmount), 0) from CustomerPaymentMaster CPM1 WITH (NOLOCK) WHERE CPM1.ClientID = CM.FinanceClientID),

                    --Comment By Shailesh Desai for remove discount field from customer payment tab
                    --,ISNULL(SUM(CPD.InvPaymentAmount), 0) + ISNULL(SUM(CPD.InvDiscountAmount), 0) As PaymentAmount 
                    COUNT(1) OVER() AS TotalCount
             FROM FinanceClientMaster CM WITH (NOLOCK)
                  LEFT OUTER JOIN CustomerPaymentMaster CPM WITH (NOLOCK) ON CPM.ClientID = CM.FinanceClientID
                  LEFT OUTER JOIN CustomerPaymentDetail CPD WITH (NOLOCK) ON CPD.CustomerPaymentMasterID = CPM.CustomerPaymentMasterID
             WHERE CM.IsActive = 1
             GROUP BY CM.FinanceClientID,
                      CM.ClientName;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

